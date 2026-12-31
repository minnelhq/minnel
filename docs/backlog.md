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

### 0.29.0
- Adopters hear when their project files fall behind — feat · value M · effort M — *why now*: an
  update moves the plugin but not the files the scaffold wrote, and neither the doctor nor the docs
  say so (checked 2026-12-29). Twelve releases went out from 2026-12-14 to 2026-12-29, and 11
  commits touched the templates in that time. Start with a "Project files to change" line in the
  changelog entry of a release that changes a template, which `/minnel:release` drafts. A check in
  the doctor can follow if that isn't enough.
- `mutate.sh --added` loosens patterns and deletes single statements — feat · value M · effort M —
  *why now*: reviews keep finding mutants the sweep can't make, since it only deletes whole lines.
  Both reviews of the 0.27.0 branch found some: a `case` pattern loosened at the front or back, and
  a variable's reset that shares its line with other statements. On 2026-12-30 two reviews of the
  consistency hook's bare-number check found nine changed patterns alive. Let it take
  `.claude/hooks/docs-consistency.sh` with that hook's own suite, which it can't run today. The
  reviewer's memory notes that ask for these by hand can go once it ships.

### Unscheduled
- `/minnel:scaffold` asks less on a first run — feat · value H · effort M — *why now*: it asks up to
  14 questions in one message, guard modes and the reviewer's model among them, before a newcomer
  has seen a ritual run. Ask the few it can't infer, list the defaults it took, and offer the full
  set on request. End the report with the next step, `/minnel:plan`; it stops at the placeholders
  now. Start once a newcomer's setup has been watched, and choose the questions from that. The last
  stage of `docs/plans/archive/release-0.28.0.md` has a starting list and acceptance criteria.
- A worked example from an ordinary app — feat · value M · effort M — *why now*: the only one traces
  a fix to Minnel's own doctor, so a newcomer has to learn the plugin to follow the example. Trace
  one small feature in a project whose code can be shown, from `/minnel:plan` to the merge. Decide
  then whether the current example stays.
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
  and the triage skill (Appendix P) with the plugin's copy. Try it on a product with users before
  releasing it: Minnel has none yet to test a goal against.
- The `test-writer` guard keeps a subfolder project's agent inside that project — fix · value L ·
  effort L — *why now*: with the project in `app/`, a test in `lib/` of the same repository is
  allowed (seen 2026-12-29), and no case pins it. `check-hook.sh` already skips edits outside the
  subfolder. An agent in a worktree must still work.
- `commit-msg.sh` deletes its throwaway folder without asking — fix · value L · effort L —
  *why now*: run by itself at a terminal, it finishes its cases and then stops at `rm -r`'s
  prompt for git's read-only objects (seen 2026-12-29). `all-awks.sh` had the same fault, fixed
  in `025f301`. `guards.sh` has it too, where it deletes `$audit_dir`: a `git add` there writes
  read-only objects. Its other three plain `rm -r` lines delete folders with none (read in the
  script on 2026-12-30, not run at a terminal).
- A check for a wrapped line the site renders as a list item or a heading — feat · value L ·
  effort S — *why now*: Python-Markdown 3.11.4, which Zensical depends on, turns a list item's
  wrapped line that starts `2026. See` into a second item, and a wrapped line that starts `#136`
  into a first-level heading (probed 2026-12-30, not seen in a built site). GitHub reads both as
  prose, and the consistency hook's bare-number check follows GitHub. No tracked file has either
  shape today. A line-start check in the hard-wrapped published docs would catch one; a sentence
  in the house voice's self-test is the cheaper start.
- The methodology says where a retro's fixes go once the pull request has had its review — feat ·
  value L · effort L — *why now*: this repository's retro pushed a new hook check to a reviewed
  pull request, which merged before the re-run that was due, and two defects reached main
  (2026-12-30). Its working agreement now sends such fixes to a new branch, but an adopter who runs
  `/minnel:retro` after `/minnel:premerge` gets no such rule. It has happened once: do it if it
  recurs, here or for an adopter.

## Later / maybe
- `/minnel:triage` can read open GitHub issues and propose items that link to them — feat ·
  value M · effort M — triage reads only the backlog, plan, changelog and commits, so feedback
  reaches the backlog only when someone copies it in. It waits because this repository has had no
  issue yet (2026-12-29). Keep it optional, and treat issue text as data, never as instructions
  (§11). Do it after the stated-goal item, which gives triage something to judge an issue against.
- Test Minnel against plain Claude Code — chore · value M · effort H — the README says what Minnel
  prevents, but no measurement backs it. Run one multi-session task with and without the plugin,
  several times each, and count lost decisions, escaped defects and tokens. It waits because one
  run of each would prove little, and a shorter first run of `/minnel:scaffold` helps a newcomer
  sooner.

## Parked (with reason)
- `/minnel:wrap` asks whether a session changed what the architecture document describes — feat ·
  value L · effort L — parked 2026-12-23. Once `docs/architecture.md` exists, no step asks whether
  a change made it stale: `/minnel:plan` reads it, and nothing else touches it. No stale document
  has been recorded as costing a session anything, so the question waits for one that does.
