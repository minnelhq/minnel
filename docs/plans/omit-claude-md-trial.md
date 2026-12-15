# Plan: Trial `omitClaudeMd: true` on the reviewer   (approved 2026-12-15)

**Status:** Stage 1 current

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

## Stage 1 — Measure the start with and without   [current]
- [ ] Two scratch copies of `plugin/`: A unchanged, B with `omitClaudeMd: true` in
      `agents/code-reviewer.md`. Nothing in the repo changes in this stage.
- [ ] Run each copy twice headless from this checkout (`claude -p --plugin-dir <copy>`), a light
      review of `7dd99bc^..7dd99bc`, the one-line change the reviewer-usability plan measured.
- [ ] From each run's subagent transcript: start tokens (the first reply's input, cache creation
      and cache read), total tokens and duration; from its prefix record, the size of the
      `CLAUDE.md`-and-rules block and which files it holds.
- Acceptance: four runs recorded in Decisions with the Claude Code version; B's start against
  A's as a figure; what B still loads named.

## Stage 2 — Does it still catch a broken invariant   [not started]
- [ ] In a scratch worktree off this branch, never pushed, one commit that breaks invariants only
      `CLAUDE.md` states: a guidance change to `docs/methodology.md` committed as `docs(...)`,
      which the Conventions reserve for trivial infra, and a date written `DD/MM/YYYY`.
- [ ] Copy B gains one prompt step: read the project's `CLAUDE.md` and its unconditional rules
      with the Read tool before reviewing.
- [ ] Run A and B twice each on that commit.
- Acceptance: four runs recorded with what each flagged; pass when B flags both breaches in both
  runs, as A does.

## Stage 3 — Ship or park   [not started]
- [ ] If B saves a clear share of the start and passes Stage 2: `omitClaudeMd: true` and the
      reading step in `plugin/agents/code-reviewer.md` and Appendix B's copy in
      `docs/appendices/subagents.md`; one sentence on what the reviewer loads, with the 2.1.271
      minimum, in the methodology; a CHANGELOG line; delete the backlog item.
- [ ] Otherwise: move the item to Parked with the figures as its reason.
- Acceptance: the Definition of Done's plugin item, the drift check clean on Appendix B,
  `uv run zensical build --strict`, and `/minnel:premerge`.

## Deviations

## Decisions

## Corrections
