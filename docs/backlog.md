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

### 0.11.0
- Find out why the consistency hook's output didn't reach a worktree session — fix · value H ·
  effort L — why now: on 2026-12-01 it flagged template drift and a stale date when run by hand,
  while the session that made the edits saw nothing, so the repo's main automatic check may be
  silent in worktree sessions.
- Correct §11's claim that the working agreement puts pushes, releases and external sends behind
  your approval — fix · value M · effort L — why now: the git guard asks before pushes; the
  template's agreement says nothing about any of the three.
- Name `minnel:code-reviewer` in full in the template pair's review bullet — fix · value M ·
  effort L — why now: a bare `code-reviewer` resolves to a user- or project-level agent of that
  name wherever an adopter has one, so the plugin's reviewer never runs.

### Unscheduled
- Plan-recovery hook: on `SessionStart` and `PreCompact`, inject the active plan's name and
  current stage — feat · value H · effort M — why now: §3 calls plan recovery the
  highest-leverage habit and recommends this hook, but nothing ships it, so the habit rests on
  the model choosing to re-read the plan.
- `/minnel:doctor`: report the plugin version at each scope against the latest release, dead
  install entries, agents that shadow the plugin's reviewer, whether the DoD and working
  agreement are found (and the agreement's file has no `paths:`), gitignored agent memory, and
  whether `jq` is installed — feat · value H · effort M — why now: each of these was found by
  hand on 2026-12-02 while moving installs to 0.10.0.
- Move version-observed operational notes out of `docs/methodology.md`, into `docs/plugin.md` or
  a dated field-notes page — debt · value M · effort M — why now: the doc is 8,400 words with
  several paragraphs past 300, and "(observed, v2.1.x)" facts go stale faster than the
  principles around them.
- State the reviewer's re-run rule once, shorter, and point to it — debt · value M · effort L —
  why now: six copies (the working agreement, the template pair, §7, Appendix A and the plugin
  agent's description) can drift, and applying the rule took judgement on each re-run.
- Cap the reviewer's memory notes: split or trim a note past about 60 lines — feat · value M ·
  effort L — why now: this repo's reviewer holds 622 lines in 13 notes, two past 110, and
  "prefer extending a note" grows them with nothing to stop it.
- An optional `PostToolUse` check hook that runs a command the project declares — feat · value M
  · effort M — why now: §7's "commit at every green checkpoint, prompted by the `PostToolUse`
  test hook" names a hook that nothing ships.
- Make `test-writer` earn its place or drop it — debt · value M · effort L — why now: its prompt
  is generic, it doesn't read the DoD's test command, and nothing tells it to keep tests offline
  and deterministic, which the reviewer now checks.

## Later / maybe
- A paths file (for example `.claude/minnel.json`) naming the DoD, backlog, plans folder,
  active-plan pointer and changelog, read by the rituals and hooks — feat — they find these from
  fixed paths or from prose today; the plan-recovery hook would need it.
- An escaped-defect count in `/minnel:retro`: `fix` commits touching code merged since the last
  retro — feat — a cheap quantitative signal for a qualitative ritual.
- A section on small teams, or drop "small teams" from the audience line — debt — §7 and §8 are
  written for one person; a shared backlog, plans and reviewer memory across people aren't
  covered.

## Parked (with reason)
- (none)
