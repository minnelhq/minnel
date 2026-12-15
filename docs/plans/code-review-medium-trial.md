# Plan: Trial `/code-review medium` before a standard review   (approved 2026-12-15)

**Status:** Stage 1 current

## Goal
Find whether a standard review gains from Claude Code's `/code-review medium` run before
`minnel:code-reviewer`, as a thorough review gains from `/code-review high`, and ship it or park
it on the figures.

Why: `/minnel:premerge` runs `/code-review high` only for a thorough review, the one depth the
reviewer-usability trial covered; there the pair found two script bugs the reviewer alone missed,
at 1.5 to 1.8 times its cost. Minnel's own code is hooks, guards and scripts, which get thorough
reviews, so this trial replays two branches of another Python project that uses Minnel's reviewer
and a Definition of Done. Nothing in that project changes. Each replayed branch is the state its
own review saw, holding a bug that review found and a later `fix` commit repaired:
- an inline-pictures change (8 files, +392/−28), later fixed to check a picture is shown before
  fetching any file;
- an HTML version for plain-text mail (8 files, +68/−22), later fixed to keep spacing in the
  built HTML and build it for any body.

## Out of scope
- `/code-review` for light reviews, and levels other than `medium`.
- Changing the reviewer agent, and anything in the replayed project.

## Models
A suggestion per stage, from what each asks for; these are judgements, not measured runs.
The trial runs all use Sonnet 5.5, as the thorough-review trial did, so the figures compare.
Reviewers keep the model the project's rules give them.

| Stage | Model | Why |
| --- | --- | --- |
| 1 | Sonnet 5.5 | Mechanical replays and reading costs. |
| 2 | Opus 5.5 | Judging which findings are real and whether the pair pays. |
| 3 | Sonnet 5.5 | A settled wording change in a skill and its appendix copy. |

## Stage 1 — Run both arms on both branches   [current]
- [ ] For each branch, a detached scratch worktree at the replayed commit; the review range runs
      from its merge base with that project's main branch.
- [ ] Headless (`claude -p --plugin-dir` with a copy of this repo's `plugin/`), Sonnet 5.5,
      effort `medium`, standard depth: the reviewer alone; and `/code-review medium <range>`
      (never `--fix` or `--comment`) followed by the reviewer briefed with its findings.
- [ ] Record each run's cost, duration, subagent tokens and findings with their severities. Two
      runs of each arm on the inline-pictures branch; one on the HTML branch, a second only if
      the arms disagree on its known bug. Remove the scratch worktrees afterwards.
- Acceptance: every run's figures and findings in Decisions, with the Claude Code version.

## Stage 2 — Judge the findings and decide   [not started]
- [ ] For each finding: real or not, against the branch's code and its later fix; whether each arm
      found each branch's known bug.
- [ ] Ship when the pair finds a real bug the reviewer alone misses, on at least one branch, at no
      more than about twice the reviewer alone's cost. Park otherwise, with the figures.
- Acceptance: a decision in Decisions, with the findings behind it.

## Stage 3 — Ship or park   [not started]
- [ ] If it ships: `plugin/skills/premerge/SKILL.md` step 6 and Appendix R's copy in
      `docs/appendices/skills-and-commands.md` run `/code-review medium` for a standard review;
      any doc that says only a thorough review runs it changes too (grep the stance); a CHANGELOG
      line; delete the backlog item.
- [ ] If it parks: move the item to Parked with the figures as its reason.
- Acceptance: the Definition of Done's plugin item, the drift check clean on Appendix R,
  `uv run zensical build --strict`, and `/minnel:premerge`.

## Deviations

## Decisions

## Corrections
