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

### Unscheduled
- Name things instead of lettering them — debt · value M · effort M — a reader landing
  mid-page can't decode "Check E", a bare "§8" or "reviewer-usability Stage 2". Give the
  consistency hook's checks names and use them outside the script (about 45 mentions: the
  changelog, reviewer memory, `house-voice.md`, ADR 0004, plans); keep § numbers and appendix
  letters, but always after a name ("the retro (§8)"); drop § numbers from the plugin's skills
  and agents, which adopters read without `methodology.md`; say what a plan stage found rather
  than its number. Add the rule to `house-voice.md` first. Released changelog entries and
  archived plans stay as records.
- A faster `mutate.sh`: run only the mutated script's cases, and mutants in parallel — chore ·
  value M · effort M — each mutant re-runs all of `guards.sh` (400 cases, about 24 s on a Mac,
  most of it starting processes), one after another, so 14 mutants of `config-audit.sh` took about
  6 minutes on 2026-12-15. `guards.sh` has no filter by script today, and each mutant already
  gets its own copy of `plugin/`.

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
- `/minnel:premerge` records each finding, and `/minnel:retro` consolidates the reviewer's notes
  against them — feat · value L · effort L — the run's record in Deviations (range, depth,
  duration, tokens, outcome) gains one line per finding: severity, file and a short description.
  The retro could then merge, correct and prune the reviewer's notes beside recent findings, after
  the Managed Agents dreams job; today no review's findings are stored, so it has no input. Those
  notes don't load at start (reviewer-usability Stage 2), so this buys note quality, not start-up
  tokens.

## Parked (with reason)
- (none)
