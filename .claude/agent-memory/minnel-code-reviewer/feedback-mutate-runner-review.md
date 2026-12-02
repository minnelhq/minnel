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
  when built in a script with a `NL` variable. Since fe5ead2 `wired()` lists [event, expr] over
  every event and covers plan-recovery, update-check and check-hook only: a moved event, a dropped
  PreCompact and a narrowed matcher are caught; the guards' `Bash` matcher, an unquoted
  `${CLAUDE_PLUGIN_ROOT}` and `"type": "prompt"` survived (select is by `endswith` on `.command`).
- **Probing mutate.sh:** build a stub plugin (`scripts/tests/guards.sh` that logs the copy's
  target and exits by a grep) and run mutate.sh from it under sh, dash, bash and each awk; it
  passed backslashes, `&`, `%`, newlines and >9 pairs on 2026-12-02. Traps found then: `status`
  is read-only in zsh; `./skills/...commit-msg` routes to guards.sh (false "survived"); each
  mutant re-copies the live tree, so an edit mid-run gives a false "caught" or a silent exit 2.
- **Signals:** INT to the group exits 130 and TERM to the pid 143 after the running suite ends,
  both removing the temp dir (dash, 2026-12-02). A suite run takes about 20 s; budget a minute
  per three mutants. Running scripts from the scratchpad: see [[feedback-review-from-archive]].

**Why:** the rule only saves reviewer time if the list is complete and readable; mutate.sh's own
correctness decides whether "caught" means anything.
**How to apply:** any branch that touches `plugin/scripts/`, `plugin/hooks/` or the DoD's
Plugin item.
