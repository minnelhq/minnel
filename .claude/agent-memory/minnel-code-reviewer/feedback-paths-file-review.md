---
name: feedback-paths-file-review
description: Probes for .claude/minnel.json (the paths file) as plan-recovery.sh, doctor.sh, the agents and the scaffold read it, and the mutants its first list left out
metadata:
  type: feedback
---

Reviewed on feat/paths-file, 2026-12-22 (range 24a0220..b429ed4). Re-check each against the code.

- **One rule, several readers.** The `usable` jq filter sits in `plan-recovery.sh` and `doctor.sh`.
  Since d53714e (2026-12-22) the two agreed on 18 odd values (edge spaces, `a//b`, `a/./b`, a tab,
  a newline, non-strings); re-run such a table when the filter changes. The rule's prose copies
  drift instead: until f417e9c the two agents left out the character rule, and the scaffold the
  edge spaces. `git grep "letters, digits"` finds most copies; the agents say "letters (A to Z)".
- **Pointer forms.** Try the pointer file inside the plans folder (`[r](r.md)`), beside it
  (`../plans/r.md`), above it, and with `%20` in a link. On review only a path holding the plans
  folder's name, or one below the pointer's folder, was found; the rest gave silence.
- **Mutants first left out, each caught since d53714e or f417e9c:** dropping `planPointer` or
  `changelog` from the doctor's known keys, and the fix sentence of three paths-file WARNs. For a
  list of keys in code, check a case uses each one.
- **Equivalent mutants (don't report):** the missing-`SOURCE` exit, `"$from"/*` widened to `*/*`,
  `!= PreCompact` as `= SessionStart`.
- **Subfolder project:** the file is read there since f7da678 (2026-12-22), and marks the project's
  folder; the two agents still read it from their own cwd ([[feedback-subfolder-root-review]]).

**Why:** the hook is silent by design, so a mismatch between readers shows up nowhere.
**How to apply:** any change to the paths file's keys, its filter or a new reader of it. See also
[[feedback-plugin-scripts-review]].
