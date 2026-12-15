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
- Open `minnel:code-reviewer`'s description with what sets it apart (a pre-merge review against
  the Definition of Done), not "Expert code review specialist", and add a short paragraph to
  `docs/plugin.md` on when to use it and when Claude Code's built-in `/code-review`, saying a
  `/code-review` run is not the pre-merge review — fix — M value, L effort — users take the two
  for one, since their names are close and only `/code-review` shows when they type `/`.
- A `/minnel:review` skill that starts `minnel:code-reviewer`: it works out the range from the
  merge base, proposes a depth with its reason, gathers the recorded check results, and reports
  the run's duration and tokens. The procedure now in the agent's description (depth, re-runs,
  records) moves into the skill, so the description fits on a line in `/agents`. Keep the agent's
  name: a rename would orphan each adopter's reviewer memory, whose folder carries the name, and
  break the working agreements that cite it — feat — H value, M effort — the reviewer has no
  command, so `/code-review` is the only review users find, and the long description is written
  for Claude, not for them.

## Later / maybe
- A paths file (for example `.claude/minnel.json`) naming the DoD, backlog, plans folder,
  active-plan pointer and changelog, read by the rituals and hooks — feat — they find these from
  fixed paths or from prose today; the plan-recovery hook already finds the pointer three ways
  (the backlog's Now section, `CLAUDE.md`'s Active plan section, `MINNEL_PLAN_POINTER`), and one
  paths file would serve it and the rituals alike.
- A section on small teams, or drop "small teams" from the audience line — debt — §7 and §8 are
  written for one person; a shared backlog, plans and reviewer memory across people aren't
  covered.

## Parked (with reason)
- (none)
