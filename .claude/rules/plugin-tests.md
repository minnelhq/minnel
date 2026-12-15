---
paths:
  - "plugin/scripts/tests/*"
---

# Plugin test cases stay in their throwaway folders

A case in `guards.sh` or `commit-msg.sh` passes a script only paths inside the case's own
`mktemp -d` folder: never `/`, `~`, the real `$HOME` or another real system path. `mutate.sh`
removes the very check that keeps a script from walking such a path. On 2026-12-15 a case passed
`/` to `config-audit.sh`, a mutant dropped its `MEMORY.md` check, and `find -L /` walked the whole
disk until it was stopped by hand.

- A guard that exists only for a real system path (`config-audit.sh`'s `/` guard) gets a reason
  in the mutant list, not a case.
- `HOME`, `CLAUDE_PROJECT_DIR` and any data folder point into the throwaway folder too.
