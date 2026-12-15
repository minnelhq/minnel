# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- docs/plans/retro-auto-memory.md

## Next

### 0.20.0
- Live runs of `/minnel:premerge` in the desktop app, and of a thorough review in an interactive
  session — chore · value M · effort L — 0.19.0 shipped the skill. Stage 3 of the archived
  reviewer-usability plan asked for a desktop run, and only `claude -p` has run the thorough path,
  where `/code-review` runs in the foreground; in a terminal it runs in the background and the skill
  must wait for it.
- `/minnel:retro` consolidates memory as a dream does, but proposes each change first — feat ·
  value M · effort M — it has two gaps. Nothing in Minnel prunes Claude Code's auto-memory folder
  (`~/.claude/projects/<project>/memory/`, or `autoMemoryDirectory`; worktrees share one):
  `config-audit.sh` would list it, and the retro would apply its checks and flag a `MEMORY.md` past
  the 200-line or 25 KB load limit. The reviewer's notes get only the audit's checks: the retro
  could also read them beside recent review reports and propose merged, corrected and pruned
  notes, after the Managed Agents dreams job. Those notes don't load at start (reviewer-usability
  Stage 2), so that half buys note quality, not start-up tokens. Document both in §1 and
  Appendix L. Claude Code's own consolidation, auto-dream, is undocumented, behind a rollout flag
  (anthropics/claude-code#112310) and deletes without asking (anthropics/claude-code#47959).

### Unscheduled
- (none)

## Later / maybe
- Trial `/code-review medium` before a standard review — feat · value M · effort L —
  `/minnel:premerge` runs `/code-review high` only for a thorough review, the one depth the
  reviewer-usability trial covered; a standard review may gain the same, at a cost that needs
  measuring.
- Trial `omitClaudeMd: true` on `minnel:code-reviewer` — feat · value M · effort L — every subagent
  loads the `CLAUDE.md` files and rules of every level, most of a light review's 24k-token start;
  the reviewer would read the project's `CLAUDE.md` and rules itself instead. Measure tokens and
  check it still flags a broken invariant (Stage 2 of the reviewer-usability plan).
- A paths file (for example `.claude/minnel.json`) naming the DoD, backlog, plans folder,
  active-plan pointer and changelog, read by the rituals and hooks — feat · value L · effort M —
  they find these from fixed paths or from prose today; the plan-recovery hook already finds the
  pointer three ways (the backlog's Now section, `CLAUDE.md`'s Active plan section,
  `MINNEL_PLAN_POINTER`), and one paths file would serve it and the rituals alike.

## Parked (with reason)
- (none)
