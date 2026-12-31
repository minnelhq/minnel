---
paths:
  - "docs/plans/**"
  - ".claude/agent-memory/**"
---

# Retro budget (trial)

A trial set on 2026-12-31, for the next two retros. Every retro so far has added configuration,
and the same pass proposes the pruning. After the second retro, tell the user whether the totals
held, and delete this file.

- A retro proposal that adds lines to `CLAUDE.md`, to a file under `.claude/rules/` or to the
  reviewer's memory names the lines it removes or replaces in the same group, so no group's word
  count rises.
- A proposal that can't name them says so, and the user decides whether it is worth the growth.
- Record each group's word count below once the changes are made, from `wc -w CLAUDE.md`,
  `cat .claude/rules/*.md | wc -w` and
  `cat .claude/agent-memory/minnel-code-reviewer/*.md | wc -w`.
- Baseline on 2026-12-31, this file included: 610, 4,044 and 22,826 words.
- After the first retro, before 0.29.0: 659, 4,081 and 22,686 words (661, 4,088 and 22,831 before it).
