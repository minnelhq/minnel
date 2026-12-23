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
  changelog lines remain, so "the commit it repaired" comes out by luck. Blaming the lines
  around it (`-L a,a+1` for hunk `-a,0`) works when both neighbours agree, but a line
  inserted into a block an older commit started blames both ways (918c216's docs.yml:
  `with:` from 713371d, `python-version` from 70e332c).
- Blame names the last commit to rewrite a line, not where the claim arose: 1955ed5's line
  blames to the refactor d262344, though `git log -S` dates the claim to 17a46fb. The
  escaped/caught call holds; "the commit it repaired" may name a move or rewrite.
- Mixed blame: a review fix that reflows or amends old lines (918c216) blames to both an
  on-branch and a pre-branch commit. Ask which source wins when body and blame disagree, and
  whether "repairs" means where the lines arose or where the defect arose (old text the
  branch made stale).
- Merge style: the classification needs merge commits. Squash merges hide review fixes;
  rebase merges hide the branch start. `/minnel:release` already allows squash merges.
- Self-reference: "the last archived plan" is the plan under review when the retro runs on
  the plan just closed (fixed 2026-12-11 as "the plan archived before this one").
- Source precedence: check the rule says which source decides when body and blame differ,
  not just which to read first; ask "which wins?" whenever a step names two sources in order
  ("read the body first, then blame" left it open until dad1203 made the body decide). With
  blame alone, 918c216 ties (7 lines on-branch, 7
  pre-branch once CLAUDE.md's reflow is skipped); only the body and the made-stale clause
  settle it as caught.
- Where the result is recorded: a count line in a section whose skeleton defines it as
  something else (Corrections = what you corrected Claude on; drift-check pair in
  `docs/appendices/skeletons.md` and the scaffold's `plans-README.md`).
- The window: check the author's dry-run window is the one the rule picks (the body used
  v0.15.1 while the rule's no-plan fallback would pick v0.16.0).
- A new record line's format should be shown, not just named ("a dated `retro:` line" had
  no example until dad1203).

- A window's end bound needs a command as its start does (2026-12-15, "before the next plan's
  file was added"). `git log --diff-filter=A -- docs/plans/archive/` lists each archive move as
  an add (the source path is outside the pathspec, so no rename pairs); on `docs/plans/` with
  default rename detection the moves show as R. Plans added straight into the archive (8eee7ac)
  and release plans also count as "the next plan".
  "Keep rename detection on" in prose isn't enough: `-c diff.renames=false` lists the plan's
  own archive move as the add; put `-M` in the quoted command. "Oldest" by date isn't "first
  to reach main" when plan branches overlap; `--topo-order` doesn't fix that either.
- Check an example built from real hashes against the repo: the retro skill's example
  "since 3ebf668, up to daf5b3f" ran backwards (daf5b3f is 3ebf668's ancestor; 2026-12-15).
- Check a recorded retro line's own claims: "repairs X (released in vN)" — verify with
  `git tag --contains X --sort=v:refname | head -1` (2214645 was written as v0.10.0, is v0.6.0).

Related: [[feedback-plan-ritual-defects]] item 25 (a ritual's procedure read as a program).

- A rule that counts lines across runs (the retro's "a kind of finding in two or more runs",
  from /premerge's finding lines; 2026-12-23): dry-run each re-run shape the premerge skill
  allows. The deeper re-run repeats the last range, so it raises the same findings again and
  one defect reads as recurring. Also check a "proposes" ritual isn't described as doing the
  change ("tidies") in the changelog and the retro paragraph in backlog and retro (§8).
