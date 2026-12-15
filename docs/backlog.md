# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- `docs/plans/omit-claude-md-trial.md`

## Next

### 0.21.0
- Trial `omitClaudeMd: true` on `minnel:code-reviewer` — feat · value M · effort L — every subagent
  loads the `CLAUDE.md` files and rules of every level, most of a light review's 24k-token start;
  the reviewer would read the project's `CLAUDE.md` and rules itself instead. Measure tokens and
  check it still flags a broken invariant (the archived reviewer-usability plan measured the start
  at 23,869 tokens). Every review pays this cost, so measure it before the `/code-review medium`
  trial, which adds its cost on top.
- Trial `/code-review medium` before a standard review — feat · value M · effort L —
  `/minnel:premerge` runs `/code-review high` only for a thorough review, the one depth the
  reviewer-usability trial covered; a standard review may gain the same, at a cost that needs
  measuring.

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
- `/minnel:retro` drafts its `retro:` line ready to apply — feat · value L · effort L — the retro
  only proposes recording its escaped-fix count, so a retro nobody follows up leaves no record: the
  reviewer-usability plan's count was missing until a later retro recorded it.

## Parked (with reason)
- (none)
