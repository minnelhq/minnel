# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- Release 0.13.0: `/minnel:doctor`, Claude-run `/accept`, the corrections owner and small
  fixes — plan: docs/plans/release-0.13.0.md

## Next

### Unscheduled
- Skip the reviewer's re-run when the new commits would count as a trivial branch on their own,
  or only apply its own suggested wording — fix · value M · effort L — why now: on the 0.13.0
  branch the rule called for a re-run after a plan-only note (c6cbfb2) and after a fix that took
  the reviewer's wording verbatim (f2df6a2).
- An optional `PostToolUse` check hook that runs a command the project declares — feat · value M
  · effort M — why now: §7's "commit at every green checkpoint, prompted by the `PostToolUse`
  test hook" names a hook that nothing ships.

## Later / maybe
- Move version-observed operational notes out of `docs/methodology.md`, into `docs/plugin.md` or
  a dated field-notes page — debt — the doc is about 8,700 words and holds four "(observed, v2.1.x)"
  notes, which go stale faster than the principles around them; its longest paragraph is 270
  words.
- A paths file (for example `.claude/minnel.json`) naming the DoD, backlog, plans folder,
  active-plan pointer and changelog, read by the rituals and hooks — feat — they find these from
  fixed paths or from prose today; the plan-recovery hook already finds the pointer three ways
  (the backlog's Now section, `CLAUDE.md`'s Active plan section, `MINNEL_PLAN_POINTER`), and one
  paths file would serve it and the rituals alike.
- An escaped-defect count in `/minnel:retro`: `fix` commits touching code merged since the last
  retro — feat — a cheap quantitative signal for a qualitative ritual.
- A section on small teams, or drop "small teams" from the audience line — debt — §7 and §8 are
  written for one person; a shared backlog, plans and reviewer memory across people aren't
  covered.

## Parked (with reason)
- (none)
