# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- 0.27.0: the `test-writer` guard and the project-scope update — plan:
  docs/plans/release-0.27.0.md

## Next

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

  It touches the backlog section (§8), the backlog template (Appendix F) with the scaffold's copy,
  and the triage command (Appendix P) with its skill. Try it on a product with users before
  releasing it: this backlog is too short to test it.

### Unscheduled
- `docs-consistency.sh --changed <base>` checks every file a branch changed — feat · value M ·
  effort L — *why now*: a run by hand with no input checks nothing and exits 0, and an edit made
  through `Bash` never triggers the hook. On 2026-12-29 a stale date and an over-long line reached
  main that way, recorded as clean. Print how many files it read, and name the command in the
  Definition of Done's internal consistency item.
- `mutate.sh --added` loosens patterns and deletes single statements — feat · value M · effort M —
  *why now*: both reviews of the 0.27.0 branch found mutants the sweep can't make, since it only
  deletes whole lines: a `case` pattern loosened at the front or back, and a variable's reset that
  shares its line with other statements. The reviewer's memory notes that ask for these by hand can
  go once it ships.
- The doctor gives a local-scope install advice that works when another entry is in the way — fix ·
  value L · effort L — *why now*: on Claude Code 2.1.358 (2026-12-29) `update --scope local` also
  moves the first entry listed, such as a worktree's, so the warning never clears. Give `in_front`
  the scope and the entry's own folder to compare with, since a local entry needn't be the main
  checkout's. The advice's wording, `--scope` and settings file (`settings.local.json`) must follow
  the scope. The reinstall works at local scope too; try it from a subfolder.
- The `test-writer` guard keeps a subfolder project's agent inside that project — fix · value L ·
  effort L — *why now*: with the project in `app/`, a test in `lib/` of the same repository is
  allowed (seen 2026-12-29), and no case pins it. `check-hook.sh` already skips edits outside the
  subfolder. An agent in a worktree must still work.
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
