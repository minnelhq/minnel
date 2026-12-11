---
name: feedback-ritual-rule-dry-run
description: How to review a ritual step that classifies commits (the retro's escaped-defect count): re-apply it to real commits and probe the cases its wording skips
metadata:
  type: feedback
---

When a ritual gains a rule Claude applies to git history (first seen 2026-12-11,
feat/retro-escaped-defects: `/minnel:retro` counts escaped `fix` commits), re-run the
author's dry run yourself rather than trusting the commit body.

How: for each fix, find its branch with `git log --format='%h %s' M^1..M^2` per first-parent
merge and the start with `git merge-base M^1 M^2`; blame the *removed* lines at the parent
(`git diff -U0 c^ c`, hunks `-a,b` with b>0, then `git blame -s -L a,a+b-1 c^ -- f`); test
each blamed commit with `git merge-base --is-ancestor <blamed> <branch-start>`.

Cases the wording tends to skip:
- A pure insertion has no line to blame (e6b1b7b's one-line awk fix); only test or
  changelog lines remain, so "the commit it repaired" comes out by luck.
- Mixed blame: a review fix that reflows or amends old lines (918c216) blames to both an
  on-branch and a pre-branch commit. Ask which source wins when body and blame disagree, and
  whether "repairs" means where the lines arose or where the defect arose (old text the
  branch made stale).
- Merge style: the classification needs merge commits. Squash merges hide review fixes;
  rebase merges hide the branch start. `/minnel:release` already allows squash merges.
- Self-reference: "the last archived plan" is the plan under review when the retro runs on
  the plan just closed.
- Where the result is recorded: a count line in a section whose skeleton defines it as
  something else (Corrections = what you corrected Claude on; Check E pair in
  `docs/appendices/skeletons.md` and the scaffold's `plans-README.md`).
- The window: check the author's dry-run window is the one the rule picks (the body used
  v0.15.1 while the rule's no-plan fallback would pick v0.16.0).

Related: [[feedback-recurring-defects]] item 25 (a ritual's procedure read as a program).
