---
paths:
  - "plugin/scripts/*.sh"
---

# A plugin script that picks its root

A script that takes its root from somewhere other than `$CLAUDE_PROJECT_DIR` (the input's `cwd`,
the current directory, or an edited file's checkout) needs the Definition of Done's root rule and
its three `guards.sh` cases in the same commit as the switch: a worktree, an unrelated
repository, and a project that isn't one. The review found this missing twice, in
`plan-recovery.sh` (0.12.0) and `doctor.sh` (0.13.0).

- Copy the `--git-common-dir` comparison from `config-audit.sh`, `plan-recovery.sh` or
  `doctor.sh` rather than writing a new one.
- Check each mutation fails at least one case with `plugin/scripts/tests/mutate.sh`: removing the
  switch must fail the worktree case, and making it unconditional must fail the
  unrelated-repository and not-a-repo cases.
