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

Usage: plugin/scripts/tests/mutate.sh FILE OLD NEW [OLD NEW]...
  FILE is relative to plugin/ (scripts/check-hook.sh). OLD and NEW are fixed strings, not
  patterns, and OLD must appear exactly once in FILE. NEW may be empty, to delete OLD.
Exits 0 when every mutant is caught, 1 when one survives or times out, 2 on a usage error, an
OLD that doesn't appear exactly once, or a suite that fails unchanged; 130 when interrupted.
Python 3.11 or later, standard library only; the suites need what they always need (bash, jq,
git).
"""

import os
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


@dataclass(frozen=True)
class Mutant:
    n: int
    old: str
    new: str

    @property
    def label(self) -> str:
        return f"{self.old} -> {self.new}".replace("\n", " ")[:100]


def fail(message: str, code: int = 2) -> NoReturn:
    print(f"mutate.sh: {message}", file=sys.stderr)
    sys.exit(code)


def parse(argv: list[str]) -> tuple[str, list[Mutant]]:
    if len(argv) < 3 or (len(argv) - 1) % 2:
        print("usage: mutate.sh FILE OLD NEW [OLD NEW]...", file=sys.stderr)
        sys.exit(2)
    file = argv[0].removeprefix("./")
    if file.startswith(("/", "..")) or "/.." in file:
        fail(f"FILE must be a path inside plugin/: {file}")
    if not (PLUGIN / file).is_file():
        fail(f"no such file under plugin/: {file}")
    pairs = argv[1:]
    return file, [Mutant(i // 2 + 1, pairs[i], pairs[i + 1]) for i in range(0, len(pairs), 2)]


def suite_for(file: str) -> str:
    return "scripts/tests/commit-msg.sh" if file == COMMIT_MSG_HOOK else "scripts/tests/guards.sh"


def only_for(file: str) -> str | None:
    """The guards.sh filter for FILE: its own cases for a script, else the whole suite."""
    parent, _, name = file.rpartition("/")
    if suite_for(file).endswith("guards.sh") and parent == "scripts" and name.endswith(".sh"):
        return name
    return None


def mutate(text: str, m: Mutant) -> str | None:
    """TEXT with OLD replaced by NEW, or None unless OLD appears exactly once."""
    if not m.old or text.count(m.old) != 1:
        return None
    return text.replace(m.old, m.new, 1)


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
    file, mutants = parse(argv)
    base_text = (PLUGIN / file).read_text()
    for m in mutants:
        if mutate(base_text, m) is None:
            print(f"error     {m.label}: OLD must appear exactly once in {file}")
            return 2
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
                (dest / file).write_text(text)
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
            return runner.run(copy_of(str(m.n), mutate(base_text, m)), suite, env_with(only),
                              timeout)

        counts = {"caught": 0, "survived": 0, "timeout": 0}
        with ThreadPoolExecutor(max_workers=jobs) as pool:
            futures = [(m, pool.submit(one, m)) for m in mutants]
            try:
                for m, future in futures:  # in the order given, each as soon as it is known
                    outcome = {"pass": "survived", "fail": "caught"}.get(future.result(),
                                                                          "timeout")
                    counts[outcome] += 1
                    print(f"{outcome:<9} {m.label}", flush=True)
            except KeyboardInterrupt:
                runner.stop_all()
                pool.shutdown(cancel_futures=True)
                raise
        cases = f"{only}'s cases" if only else "all cases"
        print(f"{len(mutants)} mutants: {counts['caught']} caught, {counts['survived']} survived,"
              f" {counts['timeout']} timed out; {round(time.monotonic() - started)} s,"
              f" {jobs} at a time, {cases}")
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
