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

### 0.9.1
- Fix §6's test-directory wording — fix · value L · effort L — why now: the only open item, and a
  patch can ship it with the README fixes already in Unreleased. §6 (`docs/methodology.md:197`)
  says `test-writer` can't write outside `Tests/`, but the guard allows only `test/`, `tests/`,
  `__tests__/`, `spec/` and `specs/`, and matches case. Check the other test-directory guard
  places the guard-change rule lists while there.

## Later / maybe
- (none)

## Parked (with reason)
- (none)
