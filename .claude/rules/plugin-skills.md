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
