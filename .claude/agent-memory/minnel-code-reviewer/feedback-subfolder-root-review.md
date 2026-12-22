---
name: feedback-subfolder-root-review
description: Probes for find_sub and the start folder in plan-recovery.sh, doctor.sh and config-audit.sh; a skill's script runs with CLAUDE_PROJECT_DIR unset, which the suite doesn't cover
metadata:
  type: feedback
---

First reviewed on fix/subfolder-project, 2026-12-22 (836e068..f7da678). Re-check against the code.

- **A skill's script isn't a hook.** Claude runs `doctor.sh` and `config-audit.sh` through the Bash
  tool, where `CLAUDE_PROJECT_DIR` is unset (checked 2026-12-22), so they start from the shell's
  current folder. Every `guards.sh` case set the variable, so the suite and the author's 48 caught
  mutants said nothing about the path users run. Run each such script with the variable unset: from
  the project, after a `cd` down, after a `cd` to the top, and from a worktree's top. The skills
  docs say `${CLAUDE_PROJECT_DIR}` is substituted in a skill's body and its `allowed-tools` rules,
  so a `SKILL.md` can pass the start folder as an argument.
- **Install matching:** a project-scope install at the top, with the shell in `docs/`, printed SKIP
  where main printed the version. Compare old and new scripts side by side on each start folder.
- **config-audit in a subfolder:** paths written from the repository's top were false "missing"
  hits, since the tail match lists only the subfolder's files.
- **Mutants left out that survived:** `.claude/CLAUDE.md` in `heading_in`, a `paths:` line in a
  working agreement above the project, and `TOP_P`'s fallback (without it, two folders outside git
  compare as "" = "" and another folder's local-scope install counts).
- **Held up:** folder names with spaces, brackets, `*` and accents, under sh and dash.

**Why:** the plan claimed every other session was unchanged, and only the unset case disproved it.
**How to apply:** any diff to a script a skill runs, or to `find_sub`. See also
[[feedback-plugin-scripts-review]] and [[feedback-config-audit-review]].
