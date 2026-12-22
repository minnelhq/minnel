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
- Compare the retro's auto-memory audit with Claude Code's own checks — chore · value M · effort L —
  Claude Code 2.1.354 (2026-12-21) warns at start-up and in `/status` when `MEMORY.md` is over its
  200-line or 25 KB load limit, and `/doctor prompt-audit` now checks saved memories. Neither did
  when 0.20.0 added the audit to `/minnel:retro`. Run both on one memory folder, then drop what
  Claude Code covers and keep the rest; the dead-path and 5 KB note checks are the likely
  survivors. A project on an older Claude Code loses whatever is dropped.
- Revisit `/code-review medium` before a standard review — chore · value L · effort L — it
  shipped on a narrow trial result (one defect in four pair runs, at about twice the cost), and
  three standard pairs are now recorded here: one in PR 95, two in PR 100. `/code-review medium`
  raised a finding that was fixed in each PR, but its own cost wasn't recorded. Decide on what it
  found, or measure one headless pair on the 5.6 models: the trial ran on Sonnet 5.5.

## Later / maybe
- Rule out a merge of commits pushed after the review — feat · value L · effort L — the
  methodology puts the review before the merge, on the final branch diff, and says nothing of a
  merge that happens by itself. GitHub's auto-merge (the desktop app's "Merge when ready") merges
  once the required checks pass, so a commit that Auto-fix or a `/ship` or `/steward` watch pushes
  after the review goes in unread. Claude Code's docs advise turning auto-merge off for a watch and
  say nothing about pairing it with Auto-fix (read 2026-12-22). Add a sentence to solo-developer
  discipline (§7) and a clause to the template's "Review before merge" rule. A plugin can't ship a
  rule and a guard sees neither switch, so guidance is all Minnel can add.
- `/minnel:premerge` records each finding, and `/minnel:retro` consolidates the reviewer's notes
  against them — feat · value L · effort L — the run's record in Deviations (range, depth, duration,
  tokens, outcome) gains one line per finding: severity, file and a short description. The retro
  could then merge, correct and prune the reviewer's notes beside recent findings. Today findings
  are summarised unevenly, in plans or PR descriptions, so it has no consistent input. Those notes
  don't load at start (the reviewer-usability plan found only their index does), so this buys note
  quality, not start-up tokens.

## Parked (with reason)
- (none)
