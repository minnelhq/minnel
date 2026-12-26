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
- The audit's index measure miscounts under Ubuntu 24.04's mawk — fix · value M · effort L —
  `loads` in `plugin/scripts/config-audit.sh` strips up to three leading spaces with
  `sub(/^ ? ? ?/, "", c)`. mawk 1.3.4 20240123, which Ubuntu 24.04 installs as `awk`, strips one
  space from a line that starts with two. A comment indented two or three spaces is then counted
  where Claude Code drops it, so `/minnel:retro` can report an index as past what loads when it
  isn't. A container run during a review on 2026-12-26 found it: ten of the `whole` cases in
  `guards.sh` fail there, on arm64 and amd64. CI doesn't show the fault, since its image is Ubuntu
  26.04 with mawk 20260129, and Homebrew's mawk passes too. Candidates: count the leading spaces
  with `substr` in place of the optional repeats (untested), and a CI job on `ubuntu-24.04` so the
  older mawk stays covered.

## Later / maybe
- (none)

## Parked (with reason)
- `/minnel:wrap` asks whether a session changed what the architecture document describes — feat ·
  value L · effort L — parked 2026-12-23. Once `docs/architecture.md` exists, no step asks whether
  a change made it stale: `/minnel:plan` reads it, and nothing else touches it. No stale document
  has been recorded as costing a session anything, so the question waits for one that does.
