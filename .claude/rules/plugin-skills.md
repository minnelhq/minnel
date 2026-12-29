---
paths:
  - "plugin/skills/*/SKILL.md"
  - "docs/appendices/skills-and-commands.md"
---

# A skill step that branches says what happens in each case

When a step depends on what exists or on an answer, the skill states the outcome for every
combination. The review found cases left unstated in four runs on two branches. The scaffold's
architecture document had three: a yes with an existing `CLAUDE.md`, a document kept elsewhere,
and a decline. The sweep of auto memory had two: an approval for a note bound for the user's
rules, and a note of the same name already in the other folder.

- Before writing the step, list the combinations: each file it reads or writes as present,
  absent or kept elsewhere; each answer as yes, no or not asked; a name given in `$ARGUMENTS`.
  Write one outcome for each. Where two share an outcome, one clause covers both.
- Say what happens on a decline as well as on an accept, and on a second run after either.
- When a step proposes to write a file, an earlier step looks for the file first, wherever the
  project may keep it.
- An approval names what it covers. A proposal the approval doesn't cover stays unapplied, and
  the skill says so.
- A report built from a list an earlier step made also covers what a later step leaves open: a
  declined commit, or a write made with no commit offered. One item gets one label.
- Before the review, list the combinations and the outcome of each in the plan's Deviations (the PR
  description when there is no plan), as mutants are listed. This rule was in place when three
  reviews in a row of `/wrap`'s closing lines (2026-12-29) each found a case left unstated.

# A summary says no more than the skill does

After changing a skill's text, read each summary of it against the new text: its `description`, the
paragraph in `docs/methodology.md` and the changelog entry. Two of those three reviews found a
summary that claimed more than the skill did, or left out a case it had gained.
