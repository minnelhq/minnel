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
- The plugin's `tests-dir-guard.sh` and `config-audit.sh`, and §6's guidance on hook paths, in
  worktree sessions — fix · value M · effort M — why now: Claude Code runs project hooks from the
  main checkout with `CLAUDE_PROJECT_DIR` set to it in a desktop-app or `EnterWorktree` session,
  so the guard blocks `test-writer` in a worktree outside the main checkout, `config-audit.sh`
  audits the main checkout's config instead of the worktree's, and the docs don't warn adopters.
- The repository's consistency hook checks a gitignored folder that is symlinked into a worktree
  when the worktree is the root (a `claude --worktree` session) — fix · value L · effort L — why
  now: `git check-ignore` refuses a path beyond a symlink, so the skip fails; trying each
  ancestor of the path fixes it.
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
