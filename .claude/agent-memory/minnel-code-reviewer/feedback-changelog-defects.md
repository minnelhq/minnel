---
name: feedback-changelog-defects
description: Changelog and release-entry defects that recur here: over-claims, status lines, category (shortened entries at a cut: [[project-release-cut-review]])
metadata:
  type: feedback
---

Defect classes seen in this repo (check these each review). Dates say when a class was first seen. Split from feedback-recurring-defects on 2026-12-12; items keep their old numbers.

1. **Changelog lines that over-claim.** Verify each `[Unreleased]` line against the document it describes, including its justification: "as §11 says" needs the trust boundary (§11) to say it (2026-11-24). On a multi-stage branch, re-read early stages' lines against later stages: 0.13.0's "the hook expects the key on every skill except `/accept`" went stale when a later stage added `doctor` to the same list (2026-12-02). A sweep's line that says "each"/"every" while the sweep kept exemptions (2026-12-15, refactor/name-checks: "name each section they cite" with ~35 bare `(§N)` pointers left in `methodology.md`): count the survivors with a grep and word the line by what changed.
10. **Status claims the next release falsifies** ("not yet in a tagged release"): ask where the line gets removed, and keep the expiring clause out of the changelog. Recompute any evidence list a backlog item cites (PR numbers, runs).
12. **Changelog category.** Corrections to content in the last tag go under Fixed; corrections to content still in `[Unreleased]` fold into its Added entry (the DoD's rule). Check with `git show <tag>:<file>`. For each `fix` commit since the tag, find the entry that names its correction. A new behaviour in a ritual that shipped in the last tag goes under Added by house precedent (0.6.0's "`/retro` prunes as well as adds"), so that is not a finding.
    A qualifier on one of several configurable guards ("the git guard by default asks") implies the others aren't configurable; the bash guard is too (`MINNEL_BASH_GUARD`). Put "by default" over the whole list (2026-12-02, §11).
    Check the commit type against the CHANGELOG category: `/minnel:release` maps `fix` → Fixed, so a `fix` commit filed under Changed is a mismatch (the README rewrite precedent was `feat` → Changed). Recurred 2026-12-15 (audience line).
    When a fix pass shortens Unreleased entries, check what fell out against CLAUDE.md's user-facing list: a consistency-hook change counts (2026-12-15, Appendix R's drift-check line dropped).

**How to apply:** check descriptive claims against current file contents, as [[feedback-claim-consistency-defects]] says. Siblings: [[feedback-claim-consistency-defects]], [[feedback-carrier-drift-defects]], [[feedback-plan-ritual-defects]], [[feedback-prose-pass-defects]], [[feedback-repo-artefact-defects]].
