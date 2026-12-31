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

- **Check the list is a list.** Flag a plan that gives only counts.
- **Mutants worth adding:** fallbacks nothing claims (`${CLAUDE_PROJECT_DIR:-...}`, an empty
  `file_path`), and a survivor the plan reports with no case and no reason.
- **hooks.json cases (guards.sh, b81f2a2):** `jq -e` exits on the *last* output only, so a case
  that `select`s one entry passes when a second, wrong entry precedes it (wiring update-check.sh
  into plan-recovery's entry too survived). `wired()` compares [event, expr] over every event for
  each script; a new hook script needs its own `wired()` line.
- **The runner (since c136c01, 2026-12-15):** `mutate.sh` is a shim that execs `mutate.py`
  (Python 3.11+). A mutant of `scripts/<name>.sh` runs only that script's `guards.sh` cases via
  `MINNEL_GUARDS_ONLY`; anything else (`command-segments.awk`, `hooks/hooks.json`, the commit-msg
  template) runs a whole suite. Mutants run in parallel (`MINNEL_MUTATE_JOBS`) with a timeout
  (`MINNEL_MUTATE_TIMEOUT`, default 10x the unchanged run, min 30 s). Filtering can only turn a
  catch into a false "survived", never a false "caught"; a timeout is the false-"caught" risk.
- **Probing it:** run `guards.sh` whole and with `MINNEL_GUARDS_ONLY=<each script>`, and diff the
  lines naming that script. Grep `plugin/scripts/*.sh` for calls to sibling scripts, since such a
  case would sit in the caller's block. `kill -INT` to a background job needs `set -m`.
- **The sweep, `--added BASE FILE` (since e560248; this shape since 103632d, 2026-12-26):**
  deletes each line FILE gained since BASE. `added_in` reads the `+` lines of each hunk body, so
  `GIT_DIFF_OPTS=-u3` (which overrides `-U0`, git 2.54) no longer sweeps context. A deletion
  `sh -n` rejects runs with `:` in the line's place when that parses, "(as :)", else as it is,
  "(no longer parses)"; both can survive and fail the run. `added_in` passes `--text` and resets at
  `diff --git`; its cases are in `guards.sh`'s `mutate.py` block.
- **Changes inside a line (2026-12-31, `mutations.py`).** The sweep also drops and loosens `case`
  alternatives, changes a regex's anchor, trailing class, `[:space:]` or `+`, and deletes a
  statement that shares its line. It takes `.claude/hooks/docs-consistency.sh` too, with that
  hook's suite. So the mutants to add by hand are what it can't make: a changed comparison
  (`<= at + 1`), a moved or dropped condition, a regex built in a variable or an awk string, a
  narrowed `case` pattern. `mutations.edits` prints nothing for text in a here-document.
- **A catch must come from a mutant that runs (2026-12-31).** At 27a6d0b `{}` stood in for an awk
  statement before `; else`: a syntax error in every awk, so it always read "caught". `0` parses
  but stops macOS awk 20200816 at run time ("illegal statement"); `length()`, used since, runs in
  all three. Extract each awk program and run each edit under awk, mawk and gawk. A line deleted
  from awk isn't parse-checked or marked: at fa94c14 `if (x) y` above an `else` line broke the
  program and read "caught", while deleting only `pd[sp]++` in `command-segments.awk` survived and
  let a force push past the bash guard. Both have a case or an edit since. For each line, compare "deletion parses" with "statement
  has its own edit".
- **Never probe the hook's sweep with GIT_DIR exported outside a clone.** From a git alias in a
  linked worktree it set `core.bare true` and the suite committed to `main` (27a6d0b). The runner
  and, after fa94c14, each suite run by itself drop git's variables since.
- **Probing the sweep:** import `mutate.py` with `importlib`, set `mutate.PLUGIN`. Fuzz
  `added_in`: random old and new files from an alphabet of awkward lines (blank, lone CR, text
  shaped like a hunk or file header, `\ No newline`, invalid UTF-8), each diff algorithm, with
  the `-U0` hunk headers under a clean environment as the oracle and `GIT_DIFF_OPTS`,
  `diff.suppressBlankEmpty` and prefix settings as variants; then mutate a scratch copy of
  `added_in` to see the fuzz fail. For the run itself, build a scratch plugin (`scripts/x.sh`
  and a two-line `scripts/tests/guards.sh`) in a scratch repository and call `mutate.main`: a
  block no case reaches must print three survivors. A counter loop's only statement "(as :)"
  times out, so set `MINNEL_MUTATE_TIMEOUT`. In zsh an unquoted `$spec` isn't split or globbed.
- Running scripts from the scratchpad: [[feedback-review-from-archive]].

**Why:** the rule only saves reviewer time if the list is complete and readable; mutate.sh's own
correctness decides whether "caught" means anything.
**How to apply:** any branch that touches `plugin/scripts/`, `plugin/hooks/` or the DoD's
Plugin item.
