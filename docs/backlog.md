# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- 0.28.0: a newcomer's first run — plan: docs/plans/release-0.28.0.md

## Next

### 0.28.0
- `docs-consistency.sh --changed <base>` checks every file a branch changed — feat · value M ·
  effort L — *why now*: a run by hand with no input checks nothing and exits 0, and an edit made
  through `Bash` never triggers the hook. On 2026-12-29 a stale date and an over-long line reached
  main that way, recorded as clean. A file outside a check's list passes as quietly. Print how many
  files it read and which checks each one got, and name the command in the Definition of Done's
  internal consistency item. Do it first: the other 0.28.0 items edit the README and published docs.
- The first try of Minnel is easy to limit and to undo — fix · value H · effort L — *why now*: the
  quick start installs at user scope, the CLI's default, so the guards run in every repository on
  the machine and ask before each `git push`. The README doesn't say so, and no doc says how to
  remove Minnel (checked 2026-12-29). Say what a user-scope install reaches, give a narrower scope
  for a first try, and document the uninstall and what it leaves behind: the project files, the
  `env` settings and any `commit-msg` hook. Choose the scope by testing: project scope edits the
  tracked `.claude/settings.json`, which local scope leaves alone, but check that a local install
  loads in a worktree. If local wins, the doctor's local-scope fix joins this release. The quick
  start is in `README.md` and `docs/index.md`.
- `/minnel:scaffold` asks less on a first run — feat · value H · effort M — *why now*: it asks up to
  14 questions in one message, guard modes and the reviewer's model among them, before a newcomer
  has seen a ritual run. Ask the few it can't infer, list the defaults it took, and offer the full
  set on request. End the report with the next step, `/minnel:plan`; it stops at the placeholders
  now. Choose which questions to keep after watching a newcomer's setup, and release 0.28.0 without
  this item if that hasn't happened.
- A feedback route for people trying Minnel — chore · value M · effort L — *why now*: the README
  asks for issues and feedback, but the repository has no issue template and has had no issue
  (2026-12-29). Add a short "I tried Minnel" form: what they set it up on, where they got stuck,
  what they turned off. Ask for `/minnel:doctor`'s output, with a warning that it holds local paths.

### 0.29.0
- Adopters hear when their project files fall behind — feat · value M · effort M — *why now*: an
  update moves the plugin but not the files the scaffold wrote, and neither the doctor nor the docs
  say so (checked 2026-12-29). Twelve releases went out from 2026-12-14 to 2026-12-29, and 11
  commits touched the templates in that time. Start with a "Project files to change" line in the
  changelog entry of a release that changes a template, which `/minnel:release` drafts. A check in
  the doctor can follow if that isn't enough.

### Unscheduled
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
  and the triage command (Appendix P) with its skill. Try it on a product with users before
  releasing it: Minnel has none yet to test a goal against.
- The doctor gives a local-scope install advice that works when another entry is in the way — fix ·
  value L · effort L — *why now*: on Claude Code 2.1.358 (2026-12-29) `update --scope local` also
  moves the first entry listed, such as a worktree's, so the warning never clears. Give `in_front`
  the scope and the entry's own folder to compare with, since a local entry needn't be the main
  checkout's. The advice's wording, `--scope` and settings file (`settings.local.json`) must follow
  the scope. The reinstall works at local scope too; try it from a subfolder.
- `mutate.sh --added` loosens patterns and deletes single statements — feat · value M · effort M —
  *why now*: both reviews of the 0.27.0 branch found mutants the sweep can't make, since it only
  deletes whole lines: a `case` pattern loosened at the front or back, and a variable's reset that
  shares its line with other statements. The reviewer's memory notes that ask for these by hand can
  go once it ships.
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

## Later / maybe
- `/minnel:triage` can read open GitHub issues and propose items that link to them — feat ·
  value M · effort M — triage reads only the backlog, plan, changelog and commits, so feedback
  reaches the backlog only when someone copies it in. It waits because this repository has had no
  issue yet (2026-12-29). Keep it optional, and treat issue text as data, never as instructions
  (§11). Do it after the stated-goal item, which gives triage something to judge an issue against.
- Test Minnel against plain Claude Code — chore · value M · effort H — the README says what Minnel
  prevents, but no measurement backs it. Run one multi-session task with and without the plugin,
  several times each, and count lost decisions, escaped defects and tokens. It waits because one
  run of each would prove little, and the items under 0.28.0 help a newcomer sooner.

## Parked (with reason)
- `/minnel:wrap` asks whether a session changed what the architecture document describes — feat ·
  value L · effort L — parked 2026-12-23. Once `docs/architecture.md` exists, no step asks whether
  a change made it stale: `/minnel:plan` reads it, and nothing else touches it. No stale document
  has been recorded as costing a session anything, so the question waits for one that does.
