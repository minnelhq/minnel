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

# A pipe's reader reads to the end

Where SIGPIPE is ignored, as in every step on a GitHub Actions runner, a writer whose reader has
left prints an error on standard error (dash's `printf: I/O error`, GNU find's `'standard
output': Broken pipe`) where it would otherwise die quietly. It is a race, so the suites can pass
on a pull request and fail on the push to main. `memory-folders.sh` did on 2026-12-25, and
`config-audit.sh` had held the same fault for a month.

- After a writer that can print such an error, use a reader that reads everything: `sed -n 1p`
  in place of `head -1` or in front of `grep -q`, and an awk with no `exit`.
- A reader that stops early may stay where the writer's standard error goes to `/dev/null`
  (`ls -t … 2>/dev/null | head -5`), or where the writer makes one write shorter than a pipe
  holds, such as a subject line.
- Give the script a case that runs it with SIGPIPE ignored, `(trap '' PIPE; …) 2>&1 >/dev/null`,
  on a fixture large enough that the writer is still writing when an early reader would leave: a
  second line for a `printf` in a loop, 2,000 files for `find`, a list longer than a pipe holds
  for a single `printf`. Check with `mutate.sh` that putting the early reader back fails it.
- `all-awks.sh` runs the suites with SIGPIPE ignored. A suite run by itself keeps the shell's
  setting, and `mutate.sh` runs its suites with the default, so the case sets its own.
