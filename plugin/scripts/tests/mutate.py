#!/usr/bin/env python3
"""Mutation check for the plugin's scripts.

Shows whether a test case notices when a behaviour is removed, as the Definition of Done's
Plugin item asks. It copies plugin/ once to a throwaway folder; for each OLD NEW pair it makes
a copy of that one with OLD replaced by NEW in FILE, then runs the suite that covers FILE on it:
commit-msg.sh for the scaffold's commit-msg hook, guards.sh for everything else.

    caught    a case failed, so the suite covers the line
    survived  every case passed: nothing pins what OLD did
    timeout   the suite ran past the time limit: unknown, since a slow run under load times out
              too. Re-run it with MINNEL_MUTATE_JOBS=1 or a larger MINNEL_MUTATE_TIMEOUT; one
              that still times out makes a script hang, so list it as caught (timeout)

For a mutant of scripts/<name>.sh, guards.sh runs only that script's cases
(MINNEL_GUARDS_ONLY=<name>.sh); any other FILE gets the whole suite. Mutants run in parallel,
MINNEL_MUTATE_JOBS at a time (default: the CPU count), and print in the order given. Each has
MINNEL_MUTATE_TIMEOUT seconds (default: ten times the unchanged run, at least 30) before its
suite is stopped, so a mutant that makes a script loop or walk a large tree can't hold the run.

Every mutant comes from the first copy, so edits made to the working tree during a run don't
reach it, and the working tree is never changed. The suite runs once unchanged first; if it
fails there, every mutant would look caught, so nothing else runs. Every OLD is checked before
that run, so a typo doesn't wait behind it.

With --added BASE, the mutants are FILE's lines that the commit BASE lacks, each deleted in
turn: a sweep for lines no case reads, to run before a review and after each fix. Blank lines
and lines that start with # are left out, such a line of a here-document included. Where a
deletion leaves a shell script its shell can't parse, ":" takes the line's place if that parses,
as it does for a block's only statement, and the mutant is marked "(as :)". A loop whose only
statement goes this way may never end, and then times out. Otherwise the deletion runs as it
is, marked "(no longer parses)": a shell runs a script as it reads it, so that mutant survives
when no case reads as far as the line, and a catch shows only that one does. A catch of any
deleted line may be a script that no longer runs, so the sweep's result is its survivors: it
doesn't replace mutants chosen by hand.

Usage: plugin/scripts/tests/mutate.sh FILE OLD NEW [OLD NEW]...
       plugin/scripts/tests/mutate.sh --added BASE FILE
  FILE is relative to plugin/ (scripts/check-hook.sh). OLD and NEW are fixed strings, not
  patterns, and OLD must appear exactly once in FILE. NEW may be empty, to delete OLD. BASE is
  a commit, such as the branch's merge base; FILE is read from the working tree.
Exits 0 when every mutant is caught, 1 when one survives or times out, 2 on a usage error, an
OLD that doesn't appear exactly once, a BASE git can't read, or a suite that fails unchanged;
130 when interrupted.
Python 3.11 or later, standard library only; the suites need what they always need (bash, jq,
git).
"""

import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path
from typing import NoReturn

PLUGIN = Path(__file__).resolve().parent.parent.parent
COMMIT_MSG_HOOK = "skills/scaffold/templates/commit-msg"
USAGE = "usage: mutate.sh FILE OLD NEW [OLD NEW]...\n       mutate.sh --added BASE FILE"
HUNK = re.compile(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@")


@dataclass(frozen=True)
class Request:
    file: str
    pairs: tuple[tuple[str, str], ...] = ()
    base: str | None = None  # set for --added


@dataclass(frozen=True)
class Mutant:
    n: int
    label: str
    text: str | None  # FILE's text with the change made; None when the change can't be made
    parses: bool = True  # False for a deletion that leaves a script its shell can't parse


def fail(message: str, code: int = 2) -> NoReturn:
    print(f"mutate.sh: {message}", file=sys.stderr)
    sys.exit(code)


def checked_file(arg: str) -> str:
    file = arg.removeprefix("./")
    if file.startswith(("/", "..")) or "/.." in file:
        fail(f"FILE must be a path inside plugin/: {file}")
    if not (PLUGIN / file).is_file():
        fail(f"no such file under plugin/: {file}")
    return file


def parse(argv: list[str]) -> Request:
    if argv[:1] == ["--added"]:
        if len(argv) != 3 or not argv[1] or argv[1].startswith("-"):
            print(USAGE, file=sys.stderr)
            sys.exit(2)
        return Request(checked_file(argv[2]), base=argv[1])
    if len(argv) < 3 or (len(argv) - 1) % 2:
        print(USAGE, file=sys.stderr)
        sys.exit(2)
    pairs = argv[1:]
    return Request(checked_file(argv[0]),
                   tuple((pairs[i], pairs[i + 1]) for i in range(0, len(pairs), 2)))


def suite_for(file: str) -> str:
    return "scripts/tests/commit-msg.sh" if file == COMMIT_MSG_HOOK else "scripts/tests/guards.sh"


def only_for(file: str) -> str | None:
    """The guards.sh filter for FILE: its own cases for a script, else the whole suite."""
    parent, _, name = file.rpartition("/")
    if suite_for(file).endswith("guards.sh") and parent == "scripts" and name.endswith(".sh"):
        return name
    return None


def mutate(text: str, old: str, new: str) -> str | None:
    """TEXT with OLD replaced by NEW, or None unless OLD appears exactly once."""
    if not old or text.count(old) != 1:
        return None
    return text.replace(old, new, 1)


def pair_mutants(text: str, pairs: tuple[tuple[str, str], ...]) -> list[Mutant]:
    return [Mutant(n, f"{old} -> {new}".replace("\n", " ")[:100], mutate(text, old, new))
            for n, (old, new) in enumerate(pairs, 1)]


def read(path: Path) -> str:
    with path.open(newline="") as f:  # as written: a carriage return stays one
        return f.read()


def lines_of(text: str) -> list[str]:
    """TEXT's lines, ends kept, split where git splits them: at a newline and nowhere else."""
    return re.findall(r"[^\n]*\n|[^\n]+", text)


def git(*args: str) -> subprocess.CompletedProcess:
    """git's result, its output as bytes: decoding as text would turn a carriage return into a
    newline."""
    return subprocess.run(["git", "-C", str(PLUGIN), *args], capture_output=True)


def added_in(diff: str) -> list[int]:
    """The new-side numbers of the lines a unified diff of one file adds. It reads each hunk's
    body, so the context git shows doesn't matter: GIT_DIFF_OPTS can widen it past -U0."""
    numbers: list[int] = []
    n = None  # the new-side number of the next body line; None in a file header
    for line in diff.split("\n"):
        if h := HUNK.match(line):
            n = int(h[1])
        elif line.startswith("diff --git "):
            n = None  # a second header, as git prints when a symlink became a file
        elif n is None:
            continue  # a header's "+++" line is no added line
        elif line.startswith("+"):
            numbers.append(n)
            n += 1
        elif line.startswith(" ") or not line:  # context; diff.suppressBlankEmpty bares a blank
            n += 1
    return numbers


def added_lines(base: str, file: str, total: int) -> list[int]:
    """The numbers, from 1, of the lines of the working tree's FILE that the commit BASE lacks."""
    if git("rev-parse", "--verify", "--quiet", f"{base}^{{commit}}").returncode:
        fail(f"not a commit git can read: {base}")
    if git("cat-file", "-e", f"{base}:./{file}").returncode:
        return list(range(1, total + 1))  # BASE has no such file, so every line is new
    # --text: a file git takes for binary would otherwise show no hunk and no added line.
    diff = git("diff", "--no-ext-diff", "--no-textconv", "--no-color", "--text", "-U0",
               "--inter-hunk-context=0", base, "--", file)
    if diff.returncode:
        fail(f"git diff {base} failed: {diff.stderr.decode(errors='replace').strip()}")
    return added_in(diff.stdout.decode(errors="replace"))


def shell_of(text: str) -> str | None:
    """The shell a script's first line names, when it is one whose -n checks syntax."""
    first = text.split("\n", 1)[0]
    if not first.startswith("#!"):
        return None
    names = (Path(word).name for word in first[2:].split())
    return next((name for name in names if name in ("sh", "bash", "dash")), None)


def parses(shell: str, text: str) -> bool:
    return subprocess.run([shell, "-n"], input=text, capture_output=True,
                          text=True).returncode == 0


def added_mutants(text: str, numbers: list[int]) -> list[Mutant]:
    """One mutant for each numbered line that isn't blank and doesn't start with #: TEXT without
    it, or with ":" in its place where only that parses."""
    lines = lines_of(text)
    shell = shell_of(text)
    if shell and not parses(shell, text):
        shell = None  # no deletion would parse either, so the check says nothing
    picked = [n for n in numbers
              if lines[n - 1].strip() and not lines[n - 1].lstrip().startswith("#")]

    def one(i: int, n: int) -> Mutant:
        line = lines[n - 1]
        shown = f"line {n}: {line.strip()}"[:80]
        without = "".join(lines[:n - 1] + lines[n:])
        if not shell or parses(shell, without):
            return Mutant(i, shown, without)
        end = "\n" if line.endswith("\n") else ""
        colon = "".join(lines[:n - 1] + [":" + end] + lines[n:])
        if parses(shell, colon):
            return Mutant(i, f"{shown} (as :)", colon)
        return Mutant(i, f"{shown} (no longer parses)", without, parses=False)

    return [one(i, n) for i, n in enumerate(picked, 1)]


def env_with(only: str | None) -> dict[str, str]:
    env = {k: v for k, v in os.environ.items() if k != "MINNEL_GUARDS_ONLY"}
    return env | ({"MINNEL_GUARDS_ONLY": only} if only else {})


def int_setting(name: str, default: int) -> int:
    raw = os.environ.get(name, "")
    if not raw:
        return default
    if not raw.isdigit() or int(raw) < 1:
        fail(f"{name} must be a whole number of 1 or more: {raw}")
    return int(raw)


class Runner:
    """Runs suites and stops every one still going on an interrupt."""

    def __init__(self) -> None:
        self._procs: set[subprocess.Popen] = set()
        self._lock = threading.Lock()
        self.stopping = False

    def run(self, copy: Path, suite: str, env: dict[str, str], timeout: float | None) -> str:
        """'pass', 'fail' or 'timeout' for SUITE run in COPY."""
        # The suite's own mktemp folders go beside the copy, so a suite stopped before it
        # cleans up leaves nothing outside the run's folder.
        scratch = copy.parent / "tmp"
        scratch.mkdir()
        env = env | {"TMPDIR": str(scratch)}
        with self._lock:
            if self.stopping:
                return "fail"
            proc = subprocess.Popen([str(copy / suite)], cwd=copy, env=env,
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                                    start_new_session=True)
            self._procs.add(proc)
        try:
            rc = proc.wait(timeout=timeout)
            return "pass" if rc == 0 else "fail"
        except subprocess.TimeoutExpired:
            self._kill(proc)
            return "timeout"
        except BaseException:  # an interrupt while waiting here, before stop_all sees the suite
            self._kill(proc)
            raise
        finally:
            with self._lock:
                self._procs.discard(proc)

    @staticmethod
    def _kill(proc: subprocess.Popen) -> None:
        try:
            os.killpg(proc.pid, signal.SIGKILL)  # the suite and every script it started
        except ProcessLookupError:
            pass
        proc.wait()

    def stop_all(self) -> None:
        with self._lock:
            self.stopping = True
            procs = list(self._procs)
        for proc in procs:
            self._kill(proc)


def on_term(_signum: int, _frame: object) -> NoReturn:
    raise KeyboardInterrupt  # a stop by kill cleans up as Ctrl-C does


def main(argv: list[str]) -> int:
    request = parse(argv)
    file = request.file
    base_text = read(PLUGIN / file)
    if request.base is None:
        mutants = pair_mutants(base_text, request.pairs)
        for m in mutants:
            if m.text is None:
                print(f"error     {m.label}: OLD must appear exactly once in {file}")
                return 2
    else:
        numbers = added_lines(request.base, file, len(lines_of(base_text)))
        mutants = added_mutants(base_text, numbers)
        if not mutants:
            print(f"no line of {file} to delete: none is new since {request.base}, apart from"
                  " blank lines and comments")
            return 0
    suite, only = suite_for(file), only_for(file)
    jobs = int_setting("MINNEL_MUTATE_JOBS", os.cpu_count() or 1)
    timeout_set = int_setting("MINNEL_MUTATE_TIMEOUT", 0)  # 0: not set
    runner = Runner()
    tmp = Path(tempfile.mkdtemp())
    signal.signal(signal.SIGTERM, on_term)
    started = time.monotonic()
    try:
        base = tmp / "base" / "plugin"
        shutil.copytree(PLUGIN, base, symlinks=True)

        def copy_of(name: str, text: str | None = None) -> Path:
            dest = tmp / name / "plugin"
            shutil.copytree(base, dest, symlinks=True)
            if text is not None:
                with (dest / file).open("w", newline="") as f:
                    f.write(text)
            return dest

        # The unchanged run gets a copy of its own, so nothing a suite leaves behind reaches a
        # mutant. A filter that names a script with no cases fails there; the whole suite runs.
        t0 = time.monotonic()
        if only and runner.run(copy_of("0"), suite, env_with(only), None) != "pass":
            only = None
        if not only and runner.run(copy_of("0-all"), suite, env_with(None), None) != "pass":
            fail(f"{suite.rpartition('/')[2]} fails with no mutation; fix that first")
        timeout = timeout_set or max(30, round(10 * (time.monotonic() - t0)))

        def one(m: Mutant) -> str:
            return runner.run(copy_of(str(m.n), m.text), suite, env_with(only), timeout)

        counts = {"caught": 0, "survived": 0, "timeout": 0}
        unparsed = 0  # caught, but the mutant didn't parse: a case reads that far, no more
        with ThreadPoolExecutor(max_workers=jobs) as pool:
            futures = [(m, pool.submit(one, m)) for m in mutants]
            try:
                for m, future in futures:  # in the order given, each as soon as it is known
                    outcome = {"pass": "survived", "fail": "caught"}.get(future.result(),
                                                                          "timeout")
                    counts[outcome] += 1
                    unparsed += outcome == "caught" and not m.parses
                    print(f"{outcome:<9} {m.label}", flush=True)
            except KeyboardInterrupt:
                runner.stop_all()
                pool.shutdown(cancel_futures=True)
                raise
        cases = f"{only}'s cases" if only else "all cases"
        weak = f" ({unparsed} of them no longer parse)" if unparsed else ""
        print(f"{len(mutants)} mutants: {counts['caught']} caught{weak},"
              f" {counts['survived']} survived, {counts['timeout']} timed out;"
              f" {round(time.monotonic() - started)} s, {jobs} at a time, {cases}")
        if counts["timeout"]:
            print("A timeout isn't a catch: re-run those mutants with MINNEL_MUTATE_JOBS=1 or a"
                  " larger MINNEL_MUTATE_TIMEOUT.")
        return 1 if counts["survived"] or counts["timeout"] else 0
    except KeyboardInterrupt:
        runner.stop_all()
        return 130
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
