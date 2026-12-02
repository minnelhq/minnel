# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- `docs/plans/release-0.14.0.md`

## Next

### 0.14.0
- Test whether `claude plugin update --scope project` run in a worktree moves that worktree's
  entry, then correct `/minnel:doctor`'s update advice or the plugin doc — fix · value M · effort L
  — why now: the doctor tells worktree users to run that update (`plugin/scripts/doctor.sh`), its
  own stale-entry warning says such an update can act on another entry, and the plugin doc's
  worktree note hedges for the same reason. The 0.14.0 cut gives a version to update to; cover a
  desktop-app worktree session in the same pass.
- An optional `PostToolUse` check hook that runs a command the project declares — feat · value M
  · effort M — why now: §7's "commit at every green checkpoint, prompted by the `PostToolUse`
  test hook" names a hook that nothing ships.

### Unscheduled
- Name `docs/plugin.md`'s has-run paragraph among the carriers in `.claude/rules/guard-changes.md`
  — chore · value L · effort L — why now: it names the guards and is the one carrier the rule
  lacks (found reviewing the rule on 2026-12-02).

## Later / maybe
- Move version-observed operational notes out of `docs/methodology.md`, into `docs/plugin.md` or
  a dated field-notes page — debt — the doc is about 8,900 words and holds four "(observed, v2.1.x)"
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
