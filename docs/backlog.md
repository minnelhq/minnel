# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- (none — no active plan)

## Next

### 0.21.2
- `/minnel:retro` counts escaped fixes up to the next plan's start, and drafts its `retro:` line
  ready to apply — fix · value M · effort L — the count runs from a plan's file to now, so a retro
  of an older plan also counts the next plan's fixes; two retros on 2026-12-15 had to stop the
  count at the next plan by hand. Drafting the line means a retro nobody follows up still leaves a
  record: the omitClaudeMd plan had none until a later retro added one.

## Later / maybe
- A paths file (for example `.claude/minnel.json`) naming the DoD, backlog, plans folder,
  active-plan pointer and changelog, read by the rituals and hooks — feat · value L · effort M —
  they find these from fixed paths or from prose today; the plan-recovery hook already finds the
  pointer three ways (the backlog's Now section, `CLAUDE.md`'s Active plan section,
  `MINNEL_PLAN_POINTER`), and one paths file would serve it and the rituals alike.
- `/minnel:premerge` records each finding, and `/minnel:retro` consolidates the reviewer's notes
  against them — feat · value L · effort L — the run's record in Deviations (range, depth, duration,
  tokens, outcome) gains one line per finding: severity, file and a short description. The retro
  could then merge, correct and prune the reviewer's notes beside recent findings; today no
  review's findings are stored, so it has no input. Those notes don't load at start (the
  reviewer-usability plan found only their index does), so this buys note quality, not start-up
  tokens.
- Revisit `/code-review medium` before a standard review — chore · value L · effort L — it
  shipped on a narrow trial result (one defect in four pair runs, at about twice the cost);
  re-judge it once a few standard reviews here or in another project have recorded the pair's
  figures.

## Parked (with reason)
- (none)
