# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- `docs/plans/release-0.15.0.md`

## Next

### 0.15.0
- Cut the reviewer's cost: it re-runs a check only when the author's evidence is missing or names
  another commit, re-runs after a Critical fix only, with one re-run at most otherwise (its
  description, Appendix A, the Definition of Done and the template) — feat · value H · effort M —
  why now: the 0.14.0 branch took six review runs, and the cut review spent 88k tokens and four
  minutes, part of it re-running suites the author had just run (2026-12-02).
- Say how the desktop app chooses a plugin copy, in `docs/plugin.md`'s worktree paragraph and in
  CONTRIBUTING's `--plugin-dir` paragraph — fix · value M · effort M — why now: a 0.14.0 live run
  showed the app passes its own account-synced copy in place of a local install of the same name,
  and the CLI ran only one of two enabled installs named `minnel`; Stage 1's desktop tests used
  scratch plugins with no synced copy (2026-12-02).

### Unscheduled
- A `commit-msg.sh` case that checks the scaffold hook's "no subject line" message — chore · value
  L · effort L — why now: `mutate.sh` showed that removing that branch goes unnoticed, since a
  later check still exits 1 (2026-12-02).
- Name `docs/plugin.md`'s has-run paragraph in `.claude/rules/guard-changes.md`, as a carrier to
  update when a guard is added, renamed or removed — chore · value L · effort L — why now: it names
  the guards and is the one carrier the rule lacks, though a change to what a guard blocks leaves
  it alone (found reviewing the rule on 2026-12-02).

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
