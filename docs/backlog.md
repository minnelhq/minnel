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

### 0.27.0
- The `test-writer` guard allows a test file outside a test directory — feat · value H · effort M —
  *why now*: it blocks `a_test.go` and `a.test.ts` beside their source, Swift's `Tests/` and a
  root `test_slug.py` (each run through the guard, 2026-12-29), and Go keeps its tests beside the
  source. In a trial that day the main conversation wrote the tests that `test-writer` had
  drafted. Settle first whether file names (`test_*.py`, `*_test.go`) or a setting decides.
- Recheck what a project-scope update moves, then correct `docs/plugin.md` and `doctor.sh` — fix ·
  value M · effort M — *why now*: both say it moves the main checkout's version from any checkout.
  On Claude Code 2.1.358 (2026-12-27), run in the main checkout, it moved a worktree's entry and
  left the main checkout's behind. A second run said it was already at the latest, so the doctor's
  warning stayed until the worktree's entry was deleted by hand. Find the rule with scratch
  plugins first.

### 0.28.0
- `/minnel:triage` works from a stated goal — feat · value M · effort M — *why now*: triage orders
  Next by value against effort, but nothing says what value is measured against, so each tag is a
  guess, at first writing and at every re-tag (noticed 2026-12-29). Four parts:
  - a goal at the top of the backlog, in one to three lines: the outcome wanted, how to tell it has
    happened, and what is out of scope. Triage names the goal each Next item serves and flags an
    item that serves none;
  - with no goal or no items, triage drafts a goal from `CLAUDE.md`'s description and proposes a few
    items from the code and docs. If the goal is declined, it works as it does now;
  - triage asks whether the work shipped since the last release moved the goal, and whether to keep,
    reword or retire it;
  - triage argues against the top two or three items in Next, before any of them has a plan.

  It touches §8, Appendix F with the scaffold's backlog template, and Appendix P with the triage
  skill. Try it on a product with users before releasing it: this backlog is too short to test it.

### Unscheduled
- `commit-msg.sh` deletes its throwaway folder without asking — fix · value L · effort L —
  *why now*: run by itself at a terminal, it finishes its cases and then stops at `rm -r`'s
  prompt for git's read-only objects (seen 2026-12-29). `all-awks.sh` had the same fault, fixed
  in `025f301`. `guards.sh` probably has it too, where it deletes `$audit_dir`, which holds a git
  repository; check its other plain `rm -r` lines.

## Later / maybe
- `/minnel:triage` can read open GitHub issues and propose items that link to them — feat ·
  value M · effort M — triage reads only the backlog, plan, changelog and commits, so feedback
  reaches the backlog only when someone copies it in. It waits because this repository has had no
  issue yet (2026-12-29). Keep it optional, and treat issue text as data, never as instructions
  (§11). Do it after the stated-goal item, which gives triage something to judge an issue against.

## Parked (with reason)
- `/minnel:wrap` asks whether a session changed what the architecture document describes — feat ·
  value L · effort L — parked 2026-12-23. Once `docs/architecture.md` exists, no step asks whether
  a change made it stale: `/minnel:plan` reads it, and nothing else touches it. No stale document
  has been recorded as costing a session anything, so the question waits for one that does.
