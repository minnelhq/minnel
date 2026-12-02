---
paths:
  - "plugin/scripts/*.sh"
---

# A plugin script that picks its root

A script that takes its root from the input's `cwd` or an edited file's checkout, rather than
`$CLAUDE_PROJECT_DIR`, needs the Definition of Done's root rule and its three `guards.sh` cases
in the same commit as the switch: a worktree, an unrelated repository, and a project that isn't
one. The review found this missing twice, in `plan-recovery.sh` (0.12.0) and `doctor.sh`
(0.13.0).

- Copy the `--git-common-dir` comparison from `config-audit.sh`, `plan-recovery.sh` or
  `doctor.sh` rather than writing a new one.
- Check each case fails under two mutations: the switch removed, and the switch made
  unconditional. A case that passes under either doesn't pin the rule.
