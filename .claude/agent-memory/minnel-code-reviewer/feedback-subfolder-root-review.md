---
name: feedback-subfolder-root-review
description: Probes for find_sub and the start folder in plan-recovery.sh, doctor.sh and config-audit.sh; a skill's script runs with CLAUDE_PROJECT_DIR unset, and argument handling needs its own mutants
metadata:
  type: feedback
---

First reviewed on fix/subfolder-project, 2026-12-22 (836e068..f7da678), again the same day on its
fixes (f7da678..7d1d002). Re-check against the code.

- **A skill's script isn't a hook.** Claude runs `doctor.sh` and `config-audit.sh` through the Bash
  tool, where `CLAUDE_PROJECT_DIR` is unset (checked 2026-12-22), so they start from the shell's
  current folder. At f7da678 every `guards.sh` case set the variable, so 48 caught mutants said
  nothing about the path users run; since 8ab99f0 the skills pass the start folder as an argument and
  the subfolder cases unset the variable. Run each such script with the variable unset: from
  the project, after a `cd` down, after a `cd` to the top, and from a worktree's top. The skills
  docs say `${CLAUDE_PROJECT_DIR}` is substituted in a skill's body and its `allowed-tools` rules,
  so a `SKILL.md` can pass the start folder as an argument.
- **Install matching:** a project-scope install at the top, with the shell in `docs/`, printed SKIP
  where main printed the version. Compare old and new scripts side by side on each start folder.
- **config-audit in a subfolder:** paths written from the repository's top were false "missing"
  hits, since the tail match lists only the subfolder's files. 8ab99f0 tries the top too, so a file
  gone from the subfolder is hidden by one at the same path at the top (accepted, a heuristic).
- **Mutants first left out, each caught since 8ab99f0:** `.claude/CLAUDE.md` in
  `heading_in`, a `paths:` line in a working agreement above the project, and `TOP_P`'s fallback
  (without it, two folders outside git compare as "" = "" and another folder's local-scope install
  counts).
- **Argument mutants that survived at 7d1d002, each caught since f46f104:** the environment variable
  beating the argument, and `shift 2` for the guarded second `shift` (caught only where `sh` is
  dash, which exits 2 on a lone `--start`; macOS `sh` doesn't).
- **Sandbox:** starting Claude in any subfolder of a repository can make `git commit` fail with
  `index.lock` (sandbox troubleshooting docs, 2026-12-22), not only in a worktree.
- **Held up:** folder names with spaces, brackets, `*` and accents, under sh and dash; a relative,
  symlinked or trailing-slash start folder; `$` in the name when the script gets it unexpanded.

**Why:** the plan claimed every other session was unchanged, and only the unset case disproved it.
**How to apply:** any diff to a script a skill runs, or to `find_sub`. See also
[[feedback-plugin-scripts-review]] and [[feedback-config-audit-review]].
