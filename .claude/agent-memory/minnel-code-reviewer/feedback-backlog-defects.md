---
name: feedback-backlog-defects
description: Defects in backlog items and backlog edits: items that plan against the repo's invariants, reorders and reflows, part-shipped items deleted whole
metadata:
  type: feedback
---

Defect classes seen in this repo (check these each review). Split from feedback-plan-ritual-defects on 2026-12-23; items keep their old numbers.

13. **Backlog items that plan against the repo's invariants**: shipping an artefact only in the plugin (every shipped artefact also appears in its appendix, or for the `CLAUDE.md` template in `templates/`; the drift check pairs it, and `docs/roll-your-own-plugin.md`'s table lists it since 2026-11-25), adding a ritual without moving its counts, a check that ignores solo product discipline (§8) deleting shipped lines or a drift-check pair, a type-to-SemVer mapping Conventional Commits doesn't give. Grep counts and pairs before accepting an effort tag.
14. **Backlog reorders and reflows.** Positional pointers ("the item below") can invert: `grep -nE '\b(above|below|after|before)\b' docs/backlog.md`. To prove a reflow lost no words, compare word multisets (`tr -s ' \n' '\n\n' | sort`, then `comm -23`).
33. **An item deleted whole when only part of it shipped** (2026-12-23, the architecture-document item: two of its three candidates shipped, the `/wrap` staleness question did not). The header says to delete the line when the item ships. Read the deleted item against the diff, candidate by candidate: what didn't ship stays as a trimmed item, or goes under Parked with its reason.

**How to apply:** check descriptive claims against current file contents, as [[feedback-claim-consistency-defects]] says. Sibling: [[feedback-plan-ritual-defects]].
