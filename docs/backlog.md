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

### 0.13.0
- `/minnel:doctor`: report the plugin version at each scope against the latest release, dead
  install entries, agents that shadow the plugin's reviewer, whether the DoD and working
  agreement are found (and the agreement's file has no `paths:`), gitignored agent memory, and
  whether `jq` is installed — feat · value H · effort M — why now: each of these was found by
  hand on 2026-12-02 while moving installs to 0.10.0.
- Let Claude run `/accept`: drop `disable-model-invocation` from it (plugin skill and Appendix K),
  give it a description saying to run it before a stage or change is reported done, and have the
  plan-recovery line ask for it before the stage is marked done. §10's "who drives" test becomes
  side effects and timing, the other six rituals stay user-only, and `docs/plugin.md`'s
  user-only paragraph and table follow — feat · value M · effort L — why now: as a user-only
  skill it falls out of use, and its two distinct checks (per-item evidence, the stage's
  acceptance criteria) go with it; it is read-only, and the plan's state shows when it is due.
- State the reviewer's re-run rule once, shorter, and point to it — debt · value M · effort L —
  why now: six copies (the working agreement, the template pair, §7, Appendix A and the plugin
  agent's description) can drift, and applying the rule took judgement on each re-run.
- `/minnel:triage` recounts any figure a why now states before keeping or writing it (step 3,
  plugin skill and Appendix P) — fix · value L · effort L — why now: both triages for 0.12.0
  wrote wrong counts into backlog items (nine copies of the re-run rule for six, three observed
  notes for four), and the review corrected two more.
- Give the "corrected twice" question one owner: `/wrap` records the session's corrections in
  the plan without proposing fixes, and `/retro` reads them across every session of the plan,
  then proposes fixes and prunes. Then draw the rituals' four cadences (task, session, plan,
  release) as a Mermaid diagram beside §10's ritual table, showing `/accept` as Claude-run after
  0.13.0 — feat · value M · effort M — why now: both rituals ask the question, often back to
  back when a plan ends with the session, yet `/wrap` leaves its answer in chat and `/retro` sees
  only its own session's transcript (Appendices L and N, §9); and no diagram places `/wrap` or
  `/release` in the loop.
- Cap the reviewer's memory notes: split or trim a note past about 60 lines — feat · value M ·
  effort L — why now: this repo's reviewer holds 683 lines in 13 notes, two past 120 (124 and
  147), and "prefer extending a note" grows them with nothing to stop it: they grew 28 lines in
  the 0.12.0 review alone.
- Appendix B says how to copy and wire `tests-dir-guard.sh` without the plugin — fix · value L ·
  effort L — why now: Appendices C and L now say this for their scripts, and B only names the
  plugin's path.
- The test-directory guard allows a `tests/` symlink that points outside the repository — fix ·
  value L · effort L — why now: found in the 0.12.0 review; the guard is a tripwire for slips,
  not a security boundary, so it ranks low.

### Unscheduled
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
