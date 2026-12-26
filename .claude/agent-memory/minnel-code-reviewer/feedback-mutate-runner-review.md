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
- **The sweep, `--added BASE FILE` (since e560248, 2026-12-26):** deletes each line FILE gained
  since BASE, taken from `git diff -U0` hunk headers; a deletion `sh -n` rejects prints
  "unparsed", isn't run and doesn't fail the run. Found at 124ce6d, so check whether fixed:
  `GIT_DIFF_OPTS=-u3` in the environment overrides `-U0` (git 2.54), so unchanged lines are
  swept; and every line of an `if …; then` / one statement / `fi` block is unparsed, while a
  case that exits before the block passes on the parse error, so a one-statement block no case
  reaches reports nothing.
- **Probing the sweep:** import `mutate.py` with `importlib`, set `mutate.PLUGIN`, and call
  `added_lines` and `added_mutants` on scratch repositories (config, environment, form feed,
  lone CR, U+2028, CRLF, no final newline, a file BASE lacks). To run the unparsed ones, wrap
  `added_mutants` to return them with `runs=True`, plus each retried with `:` in the line's
  place, and call `mutate.main` with `PLUGIN` on the worktree's `plugin/`, which it only reads.
  On `memory-folders.sh` against v0.24.0: 129 mutants, 53 unparsed, 3 of them a block's only
  statement, all 56 caught, 29 s at 4 jobs. In zsh an unquoted `$spec` isn't split.
- **Old shell runner (to 73e3955):** see `git log`. Running scripts from the scratchpad:
  [[feedback-review-from-archive]].

**Why:** the rule only saves reviewer time if the list is complete and readable; mutate.sh's own
correctness decides whether "caught" means anything.
**How to apply:** any branch that touches `plugin/scripts/`, `plugin/hooks/` or the DoD's
Plugin item.
