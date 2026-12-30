---
name: project-repo-shape
description: What the claude-methodology repo is, its structure, and the load-bearing invariants every review must check
metadata:
  type: project
---

This repo *is* the methodology it documents: prose, plus the Minnel plugin in `plugin/` (shell guards, JSON manifests, skills and agents; see [[project-plugin-minnel]]), versioned with the docs since 0.4.0.

The layout is in `CLAUDE.md`'s Layout section; read it there. Three things it doesn't say:
gitignored local-only working notes may be present (not a defect), and `.claude/` holds no copies
of the plugin's rituals, guards or agents. The plugin guide (`docs/plugin-guide.md`) and `docs/roll-your-own-plugin.md` do not
discuss licensing.

Since `omitClaudeMd: true` (0.21.0) the reviewer starts
without any `CLAUDE.md` or unconditional rule, so read `CLAUDE.md` (Invariants, Conventions: commit
types) and `.claude/rules/working-agreement.md` yourself every review; path-scoped rules
(DoD, house voice) load once you read a `.md`. The trial found low-effort runs skip `CLAUDE.md`
whatever step 2 says. A run's own prompt is the installed copy, not the branch's.

**Why:** `CLAUDE.md`'s consistency invariant; the hook checks §N and appendix letters at edit time, but only in the files it covers, and not that a reference points at the right section.
**How to apply:** every review, verify §refs against actual `## N.` headings and appendix refs against actual `## Appendix X` headings, then work through the DoD and the defect notes: [[feedback-changelog-defects]], [[feedback-claim-consistency-defects]], [[feedback-carrier-drift-defects]], [[feedback-plan-ritual-defects]], [[feedback-prose-pass-defects]], [[feedback-repo-artefact-defects]].
