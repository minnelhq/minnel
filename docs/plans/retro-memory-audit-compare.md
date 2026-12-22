# Plan: Compare the retro's auto-memory audit with Claude Code's own checks   (approved 2026-12-22)

**Status:** in progress — Stage 1 of 4

## Goal
Decide, for each auto-memory check `/minnel:retro` makes, whether to drop it, change it or keep
it now that Claude Code checks auto memory itself, and change the plugin and docs to match. The
decision rests on what each tool does with the same memory folder.

Why: since 0.20.0 the retro's `plugin/scripts/config-audit.sh` lists the auto-memory folder's
notes, flags a note over 5 KB, flags paths that no longer exist, and flags a `MEMORY.md` past the
200 lines or 25 KB that load at session start. The retro then reads the notes for duplicates,
stale entries and contradictions. Claude Code 2.1.354 added checks of its own. Its docs and
changelog, read 2026-12-22, say:
- A start-up warning and a `/status` line appear when `MEMORY.md` is over its 200-line or 25KB
  load limit (changelog 2.1.354). The limits count only what loads: YAML frontmatter and
  block-level HTML comments are stripped first. Not documented: which surfaces show the warning,
  and whether 25KB is 25,000 or 25,600 bytes.
- Claude is handed an error after a write that takes `MEMORY.md` over the limit.
- `/doctor prompt-audit` "checks saved memories" (changelog 2.1.354). It is a model-run review
  through the bundled `/claude-api` skill, needs 2.1.283, and looks for dead references and files
  that contradict each other. The docs' list of what it covers leaves memory files out, and no
  headless form is documented.
- Nothing documented covers one note's size, dead paths in memory notes, or
  `.claude/agent-memory/`.

This may end in a small change, or none:
- The index check is about ten lines of script that cost no context until the retro runs.
  Dropping it saves little and takes the check from a project on an older Claude Code.
- The retro can't read Claude Code's warning. It proposes a trim from the script's flag, so the
  flag probably has to stay even where Claude Code also warns.
- Two other findings are more likely. The script measures the raw file while Claude Code strips
  frontmatter and comments first, so the script may flag an index that loads whole. And the
  retro's reading of the notes may repeat what `/doctor prompt-audit` does.

So the decision follows a rule (Stage 2), and "no change" is an allowed result.

## Out of scope
- The retro's checks of agent memory, rules and `CLAUDE.md`. `/doctor prompt-audit` and the
  `/status` size warning overlap the retro there too, which is a wider comparison. Stage 1 records
  what it sees of it, and Stage 4 proposes a backlog item if it looks worth one.
- Raising Minnel's minimum Claude Code version (2.1.292 today).
- The 5 KB threshold and the path heuristic in `config-audit.sh`.
- Any Claude Code memory feature its docs and changelog don't describe.

## Models
A suggestion per stage, from what each asks for; these are judgements, not measured runs. The
reviewer keeps the model the project's rules give it.

| Stage | Model | Why |
| --- | --- | --- |
| 1 | Opus 5.6 | Reads free-text output and judges whether it names each seeded defect. |
| 2 | Fable 5.2 | The decision changes what adopters on an older Claude Code get. |
| 3 | Sonnet 5.6, or Opus 5.6 | Sonnet for prose only; Opus if `config-audit.sh` changes. |
| 4 | — | Review and close. |

Stage 1 drops to Sonnet 5.6 if every Claude Code check turns out to run headless. A script change
in Stage 3 has tests, mutants and three doc copies to keep in step.

---

## Stage 1 — Run both on one fixture   [current]
Nothing in the repository or a real memory folder changes; the fixture lives in a scratch folder.

- [ ] Build a scratch git repository with a short `CLAUDE.md`, and a memory folder for it holding
      one seeded defect each: a note of about 6 KB; a note naming a path that doesn't exist; two
      notes stating the same fact; a note that contradicts the fixture's `CLAUDE.md`; a note
      naming a flag that doesn't exist; and a clean note as the control.
- [ ] Four `MEMORY.md` variants, swapped in one at a time: 201 short lines; 25,300 bytes under
      200 lines; 25,700 bytes under 200 lines; 210 raw lines of which 15 are frontmatter and an
      HTML comment, so 195 load. The two byte sizes find Claude Code's threshold; the last tests
      the stripping.
- [ ] Point Claude Code at the folder with `autoMemoryDirectory`, after checking in the memory
      docs which settings files accept it.
- [ ] Minnel, deterministic: `plugin/scripts/config-audit.sh --start <fixture> <memory folder>`
      for each index variant.
- [ ] Minnel, model-run: `/minnel:retro` headless in the fixture (`claude -p --plugin-dir` with a
      copy of `plugin/`), twice, on Opus 5.6.
- [ ] Claude Code, headless first: `claude -p` in the fixture for the start-up warning on stderr,
      for each index variant; then `claude -p "/doctor prompt-audit"`, twice, on Opus 5.6. No
      headless form is documented, so record whether it runs.
- [ ] Claude Code, interactive, for whatever headless can't show: the start-up banner, `/status`
      and `/doctor prompt-audit` in a CLI session in the fixture, and whether a desktop app session
      there shows the warning. The maintainer runs these. A surface nobody runs is recorded as
      unchecked.
- [ ] Record the Claude Code version, and the tokens and cost of each model-run arm.
- Acceptance: a table in Decisions with each seeded defect and index variant against each arm
  (caught, missed or not run), the surface for each Claude Code result, and the costs.

## Stage 2 — Decide, check by check   [not started]
- [ ] For each of the script's four checks (index limit, 5 KB note, dead path, note listing) and
      for the retro's reading of auto-memory notes, choose one:
      - drop: only when Claude Code caught the seeded defect in every run, on every surface
        checked, and the retro makes no proposal from the check's output;
      - align: keep it, and change what it measures to match what Claude Code loads;
      - keep and point: keep it, and name Claude Code's check beside it in the docs;
      - keep: no change.
- [ ] Say what a project on a Claude Code older than 2.1.354 loses under each drop.
- Acceptance: the choices and their evidence in Decisions, approved by the maintainer before
  Stage 3. If every choice is "keep", Stage 3 is skipped.

## Stage 3 — Apply the decision   [not started]
- [ ] Change what the decision names — files: `plugin/scripts/config-audit.sh` (the check and its
      header comment); `plugin/skills/retro/SKILL.md` (the prune paragraph) and its copy in the
      retro skill's appendix (Appendix L, `docs/appendices/skills-and-commands.md`), with the
      prose above it; `plugin/README.md` (the `config-audit.sh` line); the context architecture's
      memory paragraph in `docs/methodology.md` if the stance changes; `docs/field-notes.md` for
      the version detail (2.1.354, 2.1.283), dated; `CHANGELOG.md` `[Unreleased]`.
- [ ] `plugin/scripts/tests/guards.sh`: each changed behaviour gets a case that fails without it,
      checked with `plugin/scripts/tests/mutate.sh`; the mutants and results go in Deviations.
- [ ] `git grep` the old wording ("200 lines or 25 KB", "auto-memory index") and fix every copy.
- [ ] Run the Definition of Done's commands that apply and record each with its commit in
      Deviations: `plugin/scripts/tests/all-awks.sh`, `claude plugin validate plugin`,
      `claude plugin validate .`, and `uv run zensical build --strict` when a published doc
      changed. If what the audit prints changes, one live `/minnel:retro` run on the fixture, with
      the Claude Code version.
- Acceptance: `/minnel:accept` passes; the consistency hook's drift check is clean on the retro
  skill's appendix copy.

## Stage 4 — Review and close   [not started]
- [ ] `/minnel:premerge` on the branch: thorough if a script changed, light if only prose (the
      skill proposes the depth).
- [ ] Add a backlog item for the wider comparison if Stage 1 showed one is worth it; set the
      backlog's Now to none; archive the plan.
- Acceptance: no Critical findings outstanding; the backlog's Now reads none.

---

## Deviations

## Decisions

## Corrections
