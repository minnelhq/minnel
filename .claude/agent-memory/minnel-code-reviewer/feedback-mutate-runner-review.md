---
name: feedback-mutate-runner-review
description: The DoD's mutant rule (author lists mutants, reviewer adds only missing ones) and how to probe plugin/scripts/tests/mutate.sh itself
metadata:
  type: feedback
---

Since the 0.14.0 branch (5f856dc, 2026-12-02) the DoD's Plugin item has the author run
`plugin/scripts/tests/mutate.sh FILE OLD NEW...` and list the mutants and results in the plan's
Deviations; the reviewer adds only mutants that list leaves out. See [[feedback-plugin-review]]
and [[feedback-plugin-scripts-review]] for which lines to mutate.

- **Check the list is a list.** On 0.14.0 the plan gave counts ("eleven mutations ... each
  failed one"), so "the ones it leaves out" couldn't be read off it. The author's mutant lists sat
  in the session scratchpad (`mut-*.sh`); compare against those if present, and flag the plan.
- **Mutants worth adding (left out on 0.14.0):** defensive fallbacks nothing claims
  (`${CLAUDE_PROJECT_DIR:-...}`, `${CLAUDE_PLUGIN_ROOT:-${HERE%/scripts}}`, an empty
  `file_path`), `hooks/hooks.json` matchers and timeouts (no case reads hooks.json), and a
  survivor the plan reports with no case and no one-line reason (`GIT_TERMINAL_PROMPT=0`).
- **hooks.json cases (guards.sh, b81f2a2):** `jq -e` exits on the *last* output only, so a case
  that `select`s one entry passes when a second, wrong entry precedes it (wiring update-check.sh
  into plan-recovery's entry too survived). Mutate each new matcher, not only the one the plan
  lists: the check hook's `Write|Edit|MultiEdit` survived on 2026-12-02. A multi-line OLD works
  when built in a script with a `NL` variable. `wired()` now compares [event, expr] over every
  event for each script, and one `jq -e … | all` case pins every hook's type and quoted root; a
  new hook script needs its own `wired()` line.
- **The runner (since c136c01, 2026-12-15):** `mutate.sh` is a shim that execs `mutate.py`
  (Python 3.11+). A mutant of `scripts/<name>.sh` runs only that script's `guards.sh` cases via
  `MINNEL_GUARDS_ONLY`; anything else (`command-segments.awk`, `hooks/hooks.json`, the commit-msg
  template) runs a whole suite. Mutants run in parallel (`MINNEL_MUTATE_JOBS`) with a timeout
  (`MINNEL_MUTATE_TIMEOUT`, default 10x the unchanged run, min 30 s). Filtering can only turn a
  catch into a false "survived", never a false "caught"; a timeout is the false-"caught" risk.
- **Probing it:** run `guards.sh` whole and with `MINNEL_GUARDS_ONLY=<each script>`, and diff the
  lines whose second field names that script: on 2026-12-15 the nine filters partitioned all 350
  lines exactly. Grep `plugin/scripts/*.sh` for calls to sibling scripts (none then), since such a
  case would sit in the caller's block. Probe with `set -m` in the probe script, or `kill -INT` to
  a background job is ignored. On 2026-12-15 INT and TERM both exited 130 with no suite or
  folder left; a filtered config-audit run takes about 4 s, three mutants 9 s at 8 jobs.
- **The sweep, `--added BASE FILE` (since e560248; this shape since 103632d, 2026-12-26):**
  deletes each line FILE gained since BASE. `added_in` reads the `+` lines of each hunk body, so
  `GIT_DIFF_OPTS=-u3` (which overrides `-U0`, git 2.54) no longer sweeps context. A deletion
  `sh -n` rejects runs with `:` in the line's place when that parses, "(as :)", else as it is,
  "(no longer parses)"; both can survive and fail the run. Three suggestions were taken the
  same day, after the re-run, and checked only by the author: `--text`, since a file git calls
  binary (`-diff`, a NUL byte) reported "none is new"; a reset at `diff --git`, since a symlink
  at BASE gives two diffs and the second's `+++` line counted as line 1; and the "+N,0" branch,
  which changed no result, dropped. `added_in` has cases in `guards.sh`'s `mutate.py` block.
- **Changes inside a line (2026-12-31, `mutations.py`).** The sweep also drops and loosens `case`
  alternatives, changes a regex's anchor, trailing class, `[:space:]` or `+`, and deletes a
  statement that shares its line. It takes `.claude/hooks/docs-consistency.sh` too, with that
  hook's suite. So the mutants to add by hand are what it can't make: a changed comparison
  (`<= at + 1`), a moved or dropped condition, a regex built in a variable or an awk string, a
  narrowed `case` pattern. `mutations.edits` prints nothing for text in a here-document.
- **Probing the sweep:** import `mutate.py` with `importlib`, set `mutate.PLUGIN`. Fuzz
  `added_in`: random old and new files from an alphabet of awkward lines (blank, lone CR, text
  shaped like a hunk or file header, `\ No newline`, invalid UTF-8), each diff algorithm, with
  the `-U0` hunk headers under a clean environment as the oracle and `GIT_DIFF_OPTS`,
  `diff.suppressBlankEmpty` and prefix settings as variants; then mutate a scratch copy of
  `added_in` to see the fuzz fail. For the run itself, build a scratch plugin (`scripts/x.sh`
  and a two-line `scripts/tests/guards.sh`) in a scratch repository and call `mutate.main`: a
  block no case reaches must print three survivors. A counter loop's only statement "(as :)"
  times out, so set `MINNEL_MUTATE_TIMEOUT`. In zsh an unquoted `$spec` isn't split or globbed.
- **Old shell runner (to 73e3955):** see `git log`. Running scripts from the scratchpad:
  [[feedback-review-from-archive]].

**Why:** the rule only saves reviewer time if the list is complete and readable; mutate.sh's own
correctness decides whether "caught" means anything.
**How to apply:** any branch that touches `plugin/scripts/`, `plugin/hooks/` or the DoD's
Plugin item.
