---
paths:
  - "plugin/scripts/*.sh"
---

# A plugin script that picks its root

A script that takes its root from somewhere other than `$CLAUDE_PROJECT_DIR` (the input's `cwd`,
the current directory, or an edited file's checkout) needs the Definition of Done's root rule and
its four `guards.sh` cases in the same commit as the switch: a worktree, an unrelated
repository, a project that isn't one, and a project in a subfolder of its repository. The review
found the first three missing twice, in `plan-recovery.sh` (0.12.0) and `doctor.sh` (0.13.0).

- Copy the `--git-common-dir` comparison from `config-audit.sh`, `plan-recovery.sh` or
  `doctor.sh` rather than writing a new one, with `find_sub`, which finds the project's folder in
  the checkout. The three copies of `find_sub` stay identical.
- A script a skill runs doesn't get `CLAUDE_PROJECT_DIR`. The skill passes `${CLAUDE_PROJECT_DIR}`,
  which Claude Code fills into its text, as an argument, and the script's cases unset the variable.
- Check each mutation fails at least one case with `plugin/scripts/tests/mutate.sh`: removing the
  switch must fail the worktree case, and making it unconditional must fail the
  unrelated-repository and not-a-repo cases.
