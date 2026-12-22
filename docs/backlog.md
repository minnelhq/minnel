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

### 0.24.0
- Rule out a merge of commits pushed after the review — feat · value L · effort L — the
  methodology puts the review before the merge, on the final branch diff, and says nothing of a
  merge that happens by itself. GitHub's auto-merge (the desktop app's "Merge when ready") merges
  once the required checks pass, so a commit that Auto-fix or a `/ship` or `/steward` watch pushes
  after the review goes in unread. Claude Code's docs advise turning auto-merge off for a watch and
  say nothing about pairing it with Auto-fix (read 2026-12-22). Add a sentence to solo-developer
  discipline (§7) and a clause to the template's "Review before merge" rule. A plugin can't ship a
  rule and a guard sees neither switch, so guidance is all Minnel can add.

## Later / maybe
- `/minnel:premerge` records each finding, and `/minnel:retro` consolidates the reviewer's notes
  against them — feat · value L · effort L — the run's record in Deviations (range, depth, duration,
  tokens, outcome) gains one line per finding: severity, file and a short description. The retro
  could then merge, correct and prune the reviewer's notes beside recent findings. Today findings
  are summarised unevenly, in plans or PR descriptions, so it has no consistent input. Those notes
  don't load at start (the reviewer-usability plan found only their index does), so this buys note
  quality, not start-up tokens.
- A `/minnel:vacuum` skill sweeps auto memory across projects — feat · value L · effort M — the
  retro audits only the folder of the project it runs in, so nothing looks across the folders under
  `~/.claude/projects/`. Two kinds of leftover build up there. A note saved in a project it isn't
  about is indexed where it doesn't apply and never recalled where it does. A folder of one or two
  notes is left by a scratch workspace or a project no longer worked on. On one machine
  (2026-12-23), 16 projects had a folder: six held at most two notes, and two notes sat in the
  wrong project. The skill would list each candidate and where it belongs (another project's
  folder, the user's rules, or nowhere), and change nothing until approved. Check first that a
  skill can read other projects' folders without a prompt for each, and what it adds to Claude
  Code's own memory checks, which the field notes cover. No cost has been measured beyond a few
  index lines loaded in each session.

## Parked (with reason)
- (none)
