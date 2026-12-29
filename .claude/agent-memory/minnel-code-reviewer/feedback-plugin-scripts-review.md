---
name: feedback-plugin-scripts-review
description: Probes for the plugin's non-guard scripts — plan-recovery.sh, doctor.sh — and the shell and echo traps in guards.sh and all-awks.sh (config-audit.sh has its own note)
metadata:
  type: feedback
---

Split from [[feedback-plugin-review]] on 2026-12-02.

- **`plan-recovery.sh`** (SessionStart + PreCompact, since 0.12.0). Probes that found defects: a
  stage heading with `\c`/`\n` (it `echo`ed file text; macOS `/bin/sh` and dash expand it), `cwd`
  inside an unrelated git repo (root taken from cwd with no common-dir check, unlike the guard and
  config-audit), a pointer line naming `docs/plans/README.md`, a plan whose `[current]` stage
  follows a `[not started]` one. Run the hook against this repo's own backlog as a smoke test. All
  four fixed in 7e1f2b6, each pinned (mutation-checked). Its root rule: cwd's checkout only when
  the project is a repo and cwd shares its `--git-common-dir`, pinned by the "project outside git
  keeps its plan" case (mutation-checked 2026-12-02). Since the 0.13.0 branch its SessionStart
  line with a stage also asks for the accept skill before the stage is marked done (pinned).
  Stage-marker regex (2026-12-15, dated `[done YYYY-MM-DD]` fix): the closing `\]` and the
  leading digit of the date are pinned by no case (mutants survive; the `\]` gap predates the fix).
  A "dated before [current]" case can't pin the regex, since `[current]` wins; use `[not started]`.
- **`config-audit.sh`**: probes moved to [[feedback-config-audit-review]] on 2026-12-12.
- **`doctor.sh`** (`/minnel:doctor`, the 0.13.0 branch, 2026-12-02). Takes its root from cwd's
  checkout as config-audit does, but on review no case covered that: deleting the `ROOT=$TOP`
  switch, or making it unconditional, left guards.sh green (the DoD's hook-safety item asks for
  worktree, unrelated-repo and non-repo cases; 850b10e added them, and each mutation now fails
  one). The plan's "a mutation per check" counted the checks, not the root logic, so mutate the
  shared plumbing too. The pinning shape is "each mutation fails some case" (removal fails the
  worktree case; unconditional fails unrelated and non-repo). Its CLI inputs (`id`, `scope`,
  `version`, `projectPath`; marketplace `source`, `repo`) matched `claude plugin list --json` on
  2.1.332; the stub only covers a non-GitHub marketplace, so the `git ls-remote` path is untested.
  Since the 0.15.0 branch it compares the running copy's `plugin.json` version with the deciding
  installs. A real `claude plugin list --json` (2.1.334, 2026-12-02) also lists the account-synced
  copy as id `minnel@synced`, `scope: "synced"`; the jq scope filter keeps it out. Since 47b6f05
  a `guards.sh` case holds such an entry and the filter mutant is caught, but only by the
  `!synced-scope entry` assertion: the entry has no `projectPath`, so the gone-folder branch
  skips it with or without the filter, and the WARN case beside it pins nothing extra.
  A variable set per entry in its loop needs a case where a later entry would inherit it: on the
  0.27.0 branch (2026-12-29) dropping the `front=` reset survived, and `--added` can't show it, as
  it deletes whole lines.
- **Shells and `echo` (2026-11-24).** `guards.sh` is bash-only and re-execs under bash when run by
  dash or a POSIX-mode bash. Probe it under `sh`, `dash`, `zsh`, `bash --posix`, and
  `POSIXLY_CORRECT=1` (bash re-enters POSIX mode from that variable). On macOS the POSIX-mode bash
  that is `/bin/sh` makes `echo` expand backslashes, so `echo "$payload"` turns JSON `\n` into raw
  newlines: that, not quoting, was the "8 false FAILs" under `sh`; dash instead aborts with a parse
  error after 35 cases. Flag any new `echo` of tool input: with `POSIXLY_CORRECT` set a JSON
  escape breaks the jq parse and the guard allows the call. The root class remains: a jq parse failure, or no `jq`, still
  reads as empty and allows.
- **`all-awks.sh`** runs `guards.sh` per awk; probe it with a broken fake awk first on PATH (exit
  1), a PATH holding only `/usr/bin:/bin` plus a jq link (skips, exit 0), `CDPATH` set, and
  `kill -TERM` under dash (EXIT trap doesn't run, temp dir leaks). Since 51ada3d (2026-12-29) the
  awks run at once with TMPDIR inside `$tmp`: interrupt it from a pty (`pty.fork`, write `\x03`),
  since `rm -r` asks about git's 0444 objects only on a terminal; a stdin of /dev/null hides it.

**Why:** these scripts read files and tool input in shells whose `echo` and parsing differ, and
their defects showed only under execution.
**How to apply:** any diff touching `plugin/scripts/plan-recovery.sh`, `config-audit.sh`,
`doctor.sh`, `guards.sh` or `all-awks.sh`. Authors get the root-switch cases from
`.claude/rules/plugin-scripts.md` (since df41403); check a new root switch against it.
