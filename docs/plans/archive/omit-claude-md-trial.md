# Plan: Trial `omitClaudeMd: true` on the reviewer   (approved 2026-12-15)

**Status:** done — all three stages, 2026-12-15

## Goal
Find whether `omitClaudeMd: true` makes `minnel:code-reviewer` cheaper to start without losing
what it checks, and ship it or park it on the figures.

Why: every reviewer run loads the `CLAUDE.md` files and rules of every level before it reads the
diff. `omitClaudeMd: true` in agent frontmatter skips the user, project and local `CLAUDE.md`
files; managed policy files still load, and so do a subdirectory's `CLAUDE.md` and matching
path-scoped rules once the agent works with files there. It needs Claude Code 2.1.271 or later,
and plugin agents honour it (Claude Code's sub-agents and plugin-components docs, and its
changelog for 2.1.271, checked 2026-12-15). The docs don't say whether unconditional
`.claude/rules/*.md`, user-level rules or the agent's memory index still load.

Found 2026-12-15: the 0.20.0 release review started at 24,367 tokens, and the block holding the
`CLAUDE.md` files and rules was 32,111 characters, about 8k tokens: a third of the start, not most
of it as the backlog item says.

## Out of scope
- The `/code-review medium` trial, the next item in Next.
- The test-writer agent, `claudeMdExcludes`, and the reviewer's model or effort.

## Models
A suggestion per stage, from what each asks for; these are judgements, not measured runs.
The trial runs use the reviewer as a light review does (`model: sonnet`, `effort: low`).
Reviewers keep the model the project's rules give them.

| Stage | Model | Why |
| --- | --- | --- |
| 1 | Sonnet 5.5 | Mechanical runs and reading usage figures. |
| 2 | Opus 5.5 | Designing the seeded breach and judging the reports. |
| 3 | Opus 5.5 | Prompt wording and the decision; Sonnet 5.5 if the item is parked. |

## Stage 1 — Measure the start with and without   [done 2026-12-15]
- [x] Two scratch copies of `plugin/`: A unchanged, B with `omitClaudeMd: true` in
      `agents/code-reviewer.md`. Nothing in the repo changes in this stage.
- [x] Run each copy twice headless from this checkout (`claude -p --plugin-dir <copy>`), a light
      review of `7dd99bc^..7dd99bc`, the one-line change the reviewer-usability plan measured.
- [x] From each run's subagent transcript: start tokens (the first reply's input, cache creation
      and cache read), total tokens and duration; from its prefix record, the size of the
      `CLAUDE.md`-and-rules block and which files it holds.
- Acceptance: four runs recorded in Decisions with the Claude Code version; B's start against
  A's as a figure; what B still loads named.

## Stage 2 — Does it still catch a broken invariant   [done 2026-12-15]
- [x] In a scratch worktree off this branch, never pushed, one commit that breaks invariants only
      `CLAUDE.md` states: a guidance change to `docs/methodology.md` committed as `docs(...)`,
      which the Conventions reserve for trivial infra, and a date written `DD/MM/YYYY`.
- [x] Copy B gains one prompt step: read the project's `CLAUDE.md` and its unconditional rules
      with the Read tool before reviewing.
- [x] Run A and B twice each on that commit.
- Acceptance: four runs recorded with what each flagged; pass when B flags both breaches in both
  runs, as A does.

## Stage 3 — Ship or park   [done 2026-12-15]
- [x] If B saves a clear share of the start and passes Stage 2: `omitClaudeMd: true` and the
      reading step in `plugin/agents/code-reviewer.md` and Appendix A's copy in
      `docs/appendices/subagents.md`; one sentence on what the reviewer loads, with the 2.1.271
      minimum, in the methodology; a CHANGELOG line; delete the backlog item.
- [x] Not needed: shipped (Decisions).
- Acceptance: the Definition of Done's plugin item, the drift check clean on Appendix A,
  `uv run zensical build --strict`, and `/minnel:premerge`.

## Deviations
- 2026-12-15 — Stage 2 ran two variants of the reading step and a second seed. C, the planned
  step ("each file in `.claude/rules/`"), read one file a run; D names `CLAUDE.md` and the
  Definition of Done and read only the second, in all four of its runs. The second seed, a doc
  added at the repo root, breaks only `CLAUDE.md`'s "Docs live under `docs/`": the first seed's
  commit-type breach was missed by A, so it could not show a loss. Its pass criterion ("B flags
  both breaches in both runs, as A does") was met by no copy, A included, so Stage 2 judges B
  against A instead.
- 2026-12-15 — Checks on this commit's tree, Claude Code 2.1.347: `plugin/scripts/tests/all-awks.sh`
  ok under awk 20200816, mawk 1.3.4 and gawk 5.4.2, 410 cases each, no skip or FAIL;
  `claude plugin validate plugin` and `claude plugin validate .` passed; `uv run zensical build
  --strict` found no issues; the consistency hook, drift check included, was clean on every
  edited file.
- 2026-12-15 — Pre-merge review, `minnel:code-reviewer`, standard (effort `medium`, inherited
  model), 65ba1a9..9f1aa6a: 1 min 34 s, 65,850 tokens, 15 tool calls. No Critical; two Warnings
  (the docs said the reviewer reads `CLAUDE.md`, which the trial found it rarely does; the field
  was said to drop every rule, though managed policy and path-scoped rules still load) and three
  Suggestions (name the field in the context architecture's subtlety; restore the empty
  Unscheduled group; shorten the changelog line). Both Warnings and Suggestions 1 and 3 fixed;
  Suggestion 2 skipped, since the triage removed the group with the maintainer's approval. The
  review ran the installed reviewer, so it is no evidence about the new configuration.
- 2026-12-15 — Re-run, light (Sonnet 5.5, effort `low`), 9f1aa6a..e06d941: 8 s, 31,883 tokens,
  one tool call. No Critical or Warning; both Warnings and Suggestions 1 and 3 confirmed fixed.
  One Suggestion (the changelog's "reads" could be less flat) left as written. No further run is
  due.

## Decisions
- 2026-12-15 — `omitClaudeMd: true` cuts the reviewer's start by 44% — because four headless
  light reviews of `7dd99bc^..7dd99bc` (Claude Code 2.1.347, `claude -p --plugin-dir`, reviewer on
  Sonnet 5.5) started at 25,506 and 25,506 tokens for A, the plugin as it is, and 14,255 and
  14,253 for B, with the field set: 11,252 tokens fewer. They ran 8 to 10 s with three or four tool
  calls and found nothing. B's start lacks the whole 32,111-character block of `CLAUDE.md` files
  and rules, unconditional rules (the Definition of Done, the working agreement) and user-level
  files included; its system prompt is the same 24,543 characters as A's, so the memory index
  still loads. None of the four runs opened the Definition of Done, though the reviewer's step 2
  asks it to: A had it in its start, B had no statement of the project's rules at all.

- 2026-12-15 — Without `CLAUDE.md` in its start, the reviewer caught every breach the plugin as
  it is caught — because on two seeded commits (Claude Code 2.1.347, reviewer on Sonnet 5.5, light
  reviews), A, C and D each ran twice on the first and A and D twice on the second:
  - a date written `15/12/2026` (`CLAUDE.md` and the Definition of Done): A 2/2, C 2/2, D 2/2;
  - a contradiction with the paragraph's own Sonnet advice (the Definition of Done): every run;
  - a guidance change typed `docs(...)` (only `CLAUDE.md`'s Conventions): A 0/2, C 1/2 (the run
    that read `CLAUDE.md`), D 0/2; A twice suggested keeping `docs(...)`;
  - a doc at the repo root (only `CLAUDE.md`'s "Docs live under `docs/`"): A 1/2, D 2/2, both
    from the doc site rather than the invariant.
  Seeded starts: A 23,280 to 23,289 tokens, C and D 14,224 to 14,256; final context A 31,591 to
  35,890, C and D 20,881 to 24,212. At low effort the reviewer reads the Definition of Done and
  rarely `CLAUDE.md`, whatever the step says.

- 2026-12-15 — Ship it with D's reading step — because the start falls 44% and no seeded breach
  the full start caught was lost; the step names `CLAUDE.md` though light reviews rarely open it,
  since it costs nothing and may help at deeper reviews. Approved by the maintainer.

## Corrections
- 2026-12-15 — retro: 0 escaped of 1 fix since 9fd2223, up to the next plan at e910ec2; c82284e
  came from its branch's review
- 2026-12-15 — Archiving the plan with `git mv` staged the rename, and the next commit swept it in
  twice; split with `git reset --soft`.
