# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- A paths file, `.claude/minnel.json` — plan: docs/plans/paths-file.md

## Next

## Later / maybe
- Find the plan and the paths file when the project is a subfolder of its repository — fix ·
  value L · effort L — `plan-recovery.sh` and `doctor.sh` switch to the repository's root, so with
  `CLAUDE_PROJECT_DIR=repo/app` they miss `repo/app/docs/backlog.md` and `.claude/minnel.json`.
  `check-hook.sh` already handles this with `git rev-parse --show-prefix`.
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
