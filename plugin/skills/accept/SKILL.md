---
name: accept
description: Check the current diff against the Definition of Done and the active plan stage's acceptance criteria. Run it before reporting a plan stage or a non-trivial change done.
---

Check the current change against the Definition of Done. Do not declare it done until
every item is verified. This check only reports: fix what it finds as a separate step.

1. Run `git diff` (and `git status`) to see exactly what changed.
2. Walk the Definition of Done (`.claude/rules/definition-of-done.md` by default) item by
   item. For each, state the command you ran or the evidence, and PASS / FAIL — not a vibe.
   An item due only before merge, such as the review, is *pending* until the branch
   is ready to merge, not FAIL.
3. Confirm the current stage's acceptance criteria in the active plan (in docs/plans/ by
   default) are met.
4. If anything FAILS or cannot be verified, stop and report it plainly. Do not work
   around it or soften the wording; list exactly what remains.
5. Only when every item passes, or is pending until merge, report the change ready,
   and say whether the plan status (Appendix D) still needs advancing and a user-facing
   line still needs drafting into CHANGELOG Unreleased (Appendix H).
