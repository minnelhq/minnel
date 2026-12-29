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

### Unscheduled
- The `test-writer` guard allows a test file outside a test directory — feat · value M · effort M —
  *why now*: in a trial on 2026-12-29 it blocked `test_slug.py` at the root of a small project, so
  the main conversation wrote the tests that `test-writer` had drafted. Settle first whether file
  names (`test_*.py`, `*_test.go`) or a setting decides.
- Recheck what a project-scope update moves, then correct `docs/plugin.md` and `doctor.sh` — fix ·
  value M · effort L — *why now*: both say it moves the main checkout's version from any checkout.
  On Claude Code 2.1.358 (2026-12-27) it moved a worktree's entry and left the main checkout's
  behind.
- A goal line at the top of the backlog, which `/minnel:triage` scores value against — feat ·
  value M · effort M — *why now*: triage orders Next by value against effort, but nothing says
  what value is measured against, so each tag is a guess, at first writing and at every re-tag
  (noticed 2026-12-29). It touches §8, Appendix F and the scaffold's backlog template, and
  Appendix P and the triage skill. Settle first what triage does when a backlog has no goal line.
- `commit-msg.sh` deletes its throwaway folder without asking — fix · value L · effort L —
  *why now*: run by itself at a terminal, it finishes its cases and then stops at `rm -r`'s
  prompt for git's read-only objects (seen 2026-12-29). `all-awks.sh` had the same fault, fixed
  in `025f301`. Check the plain `rm -r` lines in `guards.sh` too.

## Later / maybe
- (none)

## Parked (with reason)
- `/minnel:wrap` asks whether a session changed what the architecture document describes — feat ·
  value L · effort L — parked 2026-12-23. Once `docs/architecture.md` exists, no step asks whether
  a change made it stale: `/minnel:plan` reads it, and nothing else touches it. No stale document
  has been recorded as costing a session anything, so the question waits for one that does.
