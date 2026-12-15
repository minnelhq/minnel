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
- Live runs of `/minnel:premerge` in the desktop app, and of a thorough review in an interactive
  session — chore — the Definition of Done asks for a desktop run, and only `claude -p`
  has run the thorough path, where `/code-review` runs in the foreground; in a terminal it runs
  in the background and the skill must wait for it (the archived reviewer-usability plan).

## Later / maybe
- Trial `/code-review medium` before a standard review — feat — `/minnel:premerge` runs
  `/code-review high` only for a thorough review, the one depth the reviewer-usability trial
  covered; a standard review may gain the same, at a cost that needs measuring.
- Trial `omitClaudeMd: true` on `minnel:code-reviewer` — feat — every subagent loads the
  `CLAUDE.md` files and rules of every level, most of a light review's 24k-token start; the
  reviewer would read the project's `CLAUDE.md` and rules itself instead. Measure tokens and
  check it still flags a broken invariant (Stage 2 of the reviewer-usability plan).
- A paths file (for example `.claude/minnel.json`) naming the DoD, backlog, plans folder,
  active-plan pointer and changelog, read by the rituals and hooks — feat — they find these from
  fixed paths or from prose today; the plan-recovery hook already finds the pointer three ways
  (the backlog's Now section, `CLAUDE.md`'s Active plan section, `MINNEL_PLAN_POINTER`), and one
  paths file would serve it and the rituals alike.
- A section on small teams, or drop "small teams" from the audience line — debt — §7 and §8 are
  written for one person; a shared backlog, plans and reviewer memory across people aren't
  covered.
- A dreams-style consolidation of the reviewer's memory — feat — a pass, in `/minnel:retro` or
  a skill of its own, that reads the notes beside recent review reports and proposes merged,
  corrected and pruned notes, after the Managed Agents dreams job, which does this for a memory
  store. Notes don't load at start (reviewer-usability Stage 2), so it buys note quality, not
  start-up tokens.

## Parked (with reason)
- (none)
