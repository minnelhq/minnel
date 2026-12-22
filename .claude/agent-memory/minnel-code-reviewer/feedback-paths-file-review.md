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
  drift instead: the two agents leave out the character rule, and the scaffold the edge spaces.
  `git grep "letters, digits"` finds most copies; the agents' wording is "relative, has no `..`".
- **Pointer forms.** Try the pointer file inside the plans folder (`[r](r.md)`), beside it
  (`../plans/r.md`), above it, and with `%20` in a link. On review only a path holding the plans
  folder's name, or one below the pointer's folder, was found; the rest gave silence.
- **Mutants left out:** dropping `planPointer` or `changelog` from the doctor's known keys both
  survived. For a list of keys in code, check a case uses each one. On the re-run (2026-12-22) the
  fix sentence of three paths-file WARNs in the doctor could be dropped unseen: no case pins it.
- **Equivalent mutants (don't report):** the missing-`SOURCE` exit, `"$from"/*` widened to `*/*`,
  `!= PreCompact` as `= SessionStart`.
- **Subfolder project:** the file is read there since f7da678 (2026-12-22), and marks the project's
  folder; the two agents still read it from their own cwd ([[feedback-subfolder-root-review]]).

**Why:** the hook is silent by design, so a mismatch between readers shows up nowhere.
**How to apply:** any change to the paths file's keys, its filter or a new reader of it. See also
[[feedback-plugin-scripts-review]].
