---
paths:
  - "plugin/scripts/tests/*"
---

# Plugin test cases stay in their throwaway folders

A case in `guards.sh` or `commit-msg.sh` passes a script that reads, walks or writes files only
paths inside the case's own `mktemp -d` folder: never `/`, `~`, the real `$HOME` or another real
system path. `mutate.sh` removes the very check that keeps a script from walking such a path. A path
a guard only judges as text (`/proj/...` with `CLAUDE_PROJECT_DIR=/proj`) may stay. On 2026-12-15 a
mutant of `config-audit.sh`, given `/`, walked the whole disk.

- A guard that exists only for a real system path (`config-audit.sh`'s `/` guard) gets a reason
  in the mutant list, not a case.
- For such a script, `HOME`, `CLAUDE_PROJECT_DIR` and any data folder point into the throwaway
  folder too.
- A suite starts with `unset $(git rev-parse --local-env-vars)`. Run from a git alias, it would
  otherwise write to the repository `GIT_DIR` names.
