---
name: feedback-plugin-scripts-review
description: Probes for the plugin's non-guard scripts — plan-recovery.sh, config-audit.sh — and the shell and echo traps in guards.sh and all-awks.sh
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
- **`config-audit.sh`, the retro's read-only audit (first reviewed 2026-11-24).** Mutate it in a
  `git archive` copy: each `list_files` location, `find -L` (symlinked rules), the anchored tail
  match (`docs/c.js` beside `docs/c.json`), the `./` strip, the git-remote skip (a blanket `@` skip
  hid `node_modules/@types/...`) and a line-start `@import` must each fail a guards.sh case. A new
  file location needs its own case. `${CLAUDE_PLUGIN_ROOT}` (and `${CLAUDE_PROJECT_DIR}`) are
  substituted in a plugin skill's body and `allowed-tools` Bash rules, not in the Bash tool's
  environment. To run it under dash, put an `sh -> /bin/dash` link first on PATH and run
  `./guards.sh`. Claude Code's `/doctor prompt-audit` overlaps it for instruction files; check the
  docs keep that positioning.
- **`doctor.sh`** (`/minnel:doctor`, the 0.13.0 branch, 2026-12-02). Takes its root from cwd's
  checkout as config-audit does, but on review no case covered that: deleting the `ROOT=$TOP`
  switch, or making it unconditional, left guards.sh green (the DoD's hook-safety item asks for
  worktree, unrelated-repo and non-repo cases; 850b10e added them, and each mutation now fails
  one). The plan's "a mutation per check" counted the checks, not the root logic, so mutate the
  shared plumbing too. The pinning shape is "each mutation fails some case" (removal fails the
  worktree case; unconditional fails unrelated and non-repo); a rule asking each case to fail both
  is unsatisfiable (flagged on `.claude/rules/plugin-scripts.md`, 2026-12-02). doctor.sh and
  config-audit.sh take root from the process's current directory, which the DoD's "input's
  `cwd` or an edited file's checkout" wording doesn't name. Its CLI inputs (`id`, `scope`,
  `version`, `projectPath`; marketplace `source`, `repo`) matched `claude plugin list --json` on
  2.1.332; the stub only covers a non-GitHub marketplace, so the `git ls-remote` path is untested.
  Since the 0.15.0 branch it compares the running copy's `plugin.json` version with the deciding
  installs. A real `claude plugin list --json` (2.1.334, 2026-12-02) also lists the account-synced
  copy as id `minnel@synced`, `scope: "synced"`; the jq scope filter keeps it out. Since 47b6f05
  a `guards.sh` case holds such an entry and the filter mutant is caught, but only by the
  `!synced-scope entry` assertion: the entry has no `projectPath`, so the gone-folder branch
  skips it with or without the filter, and the WARN case beside it pins nothing extra.
- **Shells and `echo` (2026-11-24).** `guards.sh` is bash-only and re-execs under bash when run by
  dash or a POSIX-mode bash. Probe it under `sh`, `dash`, `zsh`, `bash --posix`, and
  `POSIXLY_CORRECT=1` (bash re-enters POSIX mode from that variable). On macOS the POSIX-mode bash
  that is `/bin/sh` makes `echo` expand backslashes, so `echo "$payload"` turns JSON `\n` into raw
  newlines: that, not quoting, was the "8 false FAILs" under `sh`; dash instead aborts with a parse
  error after 35 cases. The guards used to read input with `echo "$INPUT" | jq`, so with
  `POSIXLY_CORRECT` set any JSON escape broke the parse and the guard allowed the call; for
  tests-dir-guard that meant nearly every test-writer Write. Fixed in 32b0a0b (printf '%s\n');
  flag any new `echo` of tool input. The root class remains: a jq parse failure, or no `jq`, still
  reads as empty and allows.
- **`all-awks.sh`** runs `guards.sh` per awk; probe it with a broken fake awk first on PATH (exit
  1), a PATH holding only `/usr/bin:/bin` plus a jq link (skips, exit 0), `CDPATH` set, and
  `kill -TERM` under dash (EXIT trap doesn't run, temp dir leaks).

**Why:** these scripts read files and tool input in shells whose `echo` and parsing differ, and
their defects showed only under execution.
**How to apply:** any diff touching `plugin/scripts/plan-recovery.sh`, `config-audit.sh`,
`doctor.sh`, `guards.sh` or `all-awks.sh`. Authors get the root-switch cases from
`.claude/rules/plugin-scripts.md` (since df41403); check a new root switch against it.
