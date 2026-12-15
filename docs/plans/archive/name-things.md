# Plan: Name things instead of lettering them   (approved 2026-12-15)

**Status:** done — all five stages, 2026-12-15

## Goal
A reader landing mid-page can decode every reference: a section, a consistency check, an appendix
or a plan stage is named before any number or letter ("the retro (§8)"), and the consistency
hook's checks have names in place of letters. Released changelog entries and archived plans stay
as records.

Why: "Check E", a bare "§8" or "reviewer-usability Stage 2" mean nothing without the file they
point into. The hook's letters appear only in its comments, yet the docs, rules, ADR 0004 and the
reviewer's memory cite them. The plugin's skills and hooks cite `§N` although adopters read them
without `methodology.md`.

Found 2026-12-15: about 250 `§N` mentions outside the archive, an estimated 70 of them bare; 9 in
`plugin/` (`skills/plan/SKILL.md`, which the drift check pairs with Appendix J; `hooks.json`'s
description; comments in `check-hook.sh` and `plan-recovery.sh`). Check letters outside the hook:
`house-voice.md`, `guard-changes.md`, ADR 0004 and about 25 lines of reviewer memory; every
changelog mention is in a released entry.

## Out of scope
- Renumbering sections or re-lettering appendices.
- The section-reference check's behaviour.
- Released changelog entries, archived plans, ADR bodies beyond ADR 0004's check letters, and
  `LICENSE`.

## Models
A suggestion per stage, from what each asks for; these are judgements, not measured runs.
Reviewers keep the model the project's rules give them.

| Stage | Model | Why |
|---|---|---|
| 1 | Opus 5.5 | The names are a design choice everything else follows. |
| 2 | Sonnet 5.5 | Settled names, grep-checkable. Opus 5.5 if the hook's comments need restructuring. |
| 3 | Sonnet 5.5 | Nine mentions; the drift check verifies the Appendix J copy. |
| 4 | Opus 5.5 | An estimated 70 bare references, each a wording judgement. Sonnet 5.5 if Stage 1's names cover them. |
| 5 | Sonnet 5.5 | A handful of lines. |

---

## Stage 1 — The rule and the names   [done 2026-12-15]
- [x] `house-voice.md` gains the rule: name before number or letter; no bare `§N`, check letter
      or stage number in prose; the plugin cites no `§`; records stay as written; headings,
      tables of sections and the section-reference check's own syntax are exempt
- [x] Names for the hook's checks, and a short name for each methodology section, recorded below
- Acceptance: the rule reads on its own to someone who hasn't seen the backlog item; no name
  clashes with an existing term (`git grep` each).

## Stage 2 — The hook's checks by name   [done 2026-12-15]
- [x] `docs-consistency.sh`: each section header and comment uses the name; one header comment
      maps names to the old letters, which released changelog entries keep. No behaviour change
- [x] Every mention outside the script: `house-voice.md`, `guard-changes.md`, ADR 0004 (with a
      dated amendment line), reviewer memory
- [x] CHANGELOG Unreleased › Changed
- Acceptance: `git grep -E 'Checks? [A-H]\b'` finds only released changelog entries and archived
  plans; the hook, run on a doc of each kind, reports exactly what it did before.

## Stage 3 — The plugin cites no section numbers   [done 2026-12-15]
- [x] `plugin/skills/plan/SKILL.md` and Appendix J's copy, `hooks.json`'s description, and the
      comments in `check-hook.sh` and `plan-recovery.sh` say what the section holds
- [x] CHANGELOG Unreleased › Changed
- Acceptance: `git grep '§' -- plugin` finds nothing but the icon; the drift check is clean on
  Appendix J; `all-awks.sh` and both `claude plugin validate` runs pass.

## Stage 4 — Narrative docs name before they number   [done 2026-12-15]
- [x] Each bare `§N` in `methodology.md`, `field-notes.md`, `worked-example.md`, `plugin.md`,
      `README.md`, `docs/index.md`, the appendices' prose, `CLAUDE.md`, `.claude/rules/`, the
      `add-section` skill and reviewer memory gains its name; `LICENSE §6` stays
- [x] The `add-section` skill says to update a section's name wherever it is cited when the
      section is retitled
- [x] CHANGELOG Unreleased › Changed
- Acceptance: every remaining `§N` follows a name or is exempt, checked by hand from a grep; the
  section-reference check passes on each edited doc; `uv run zensical build --strict` is clean.

## Stage 5 — Plan stages by what they found, and close   [done 2026-12-15]
- [x] `docs/backlog.md` and reviewer memory say what a plan stage found rather than its number;
      delete the backlog item
- [x] Archive the plan and reset Now
- Acceptance: `git grep -iE 'stage [0-9]'` outside `docs/plans/` finds no bare stage number.

## Names
The consistency hook's checks, with the letters released changelog entries keep:

| Letter | Name | What it checks |
|---|---|---|
| A | cross-reference check | each `§N` and `Appendix X` resolves to a heading |
| B | spelling check | curated US spellings |
| C | repo-link check | an intra-repo Markdown link resolves to a file |
| D | date-format check | dates are ISO `YYYY-MM-DD` |
| E | drift check | an appendix artefact matches its plugin copy |
| F | last-updated check | an edited doc's "Last updated" date is today's |
| G | line-length check | no line over 100 columns in the hard-wrapped files |
| H | ignored-path check | no tracked file names a gitignored path |

"Repo-link" keeps it apart from Zensical's own link checking, which `mkdocs.yml` mentions.

The methodology's sections, by the words of their headings. A citation names the thing it points
at when that's clearer ("the retro (§8)"), and falls back on these:

| § | Name |
|---|---|
| 1 | context architecture |
| 2 | the core loop |
| 3 | plans |
| 4 | the subagent roster |
| 5 | the model and mode matrix |
| 6 | hooks |
| 7 | solo-developer discipline |
| 8 | solo product discipline |
| 9 | sessions and git hygiene |
| 10 | skills and commands |
| 11 | the trust boundary |

## Deviations
- 2026-12-15 — Stage 1: the rule lives in its own file, `.claude/rules/name-before-number.md`,
  with `house-voice.md` pointing at it. `house-voice.md` loads only for Markdown (its `*.md`
  pattern matches at any depth, as the review found in Claude Code's memory docs), and the rule
  also covers the hook, the plugin's scripts and `hooks.json`. The rule file loads for any
  Markdown and for any file under `.claude/` and `plugin/`.
- 2026-12-15 — the branch, `refactor/name-checks`, starts from `feat/retro-auto-memory` (PR 89,
  which carries this backlog item), to be rebased onto `main` once 89 merges.
- 2026-12-15 — Stage 2: the hook's letter-prefixed shell names went too (`check_e` is
  `check_drift`, `d_re` is `date_re`, and so on), since a reader of the script meets them before
  the comments. Three letter mentions stay on purpose: the hook's header line mapping the names to
  Checks A to H, ADR 0004's dated amendment record, and the backlog item this plan deletes.
- 2026-12-15 — Stage 2 check: the hook from before the change and after it, run in a scratch copy
  of this commit's tree on a doc with one fault for each Markdown check, a live plan, both sides
  of the Appendix J pair, a `.claude/` rule and a clean doc, printed identical output and exit
  codes, and every check fired. `sh -n` parses the new script.
- 2026-12-15 — Stage 3: each citation was dropped, not swapped for a name. Each sat beside text
  that already says what it means ("the check at the moment of the edit", "the active-plan
  pointer"), and adopters have no methodology to look a name up in either. No behaviour changed
  (comments, a hook description and skill wording), so there are no mutants to list.
- 2026-12-15 — Stage 3 checks, on this commit: `plugin/scripts/tests/all-awks.sh` passed, 405
  cases under each of awk 20200816, mawk 1.3.4 and gawk 5.4.2, no skip (1 min 38 s);
  `claude plugin validate plugin` and `claude plugin validate .` passed; the consistency hook is
  clean on Appendix J and the plan skill.
- 2026-12-15 — Stage 4: a parenthesised `(§N)` or `(see §N)` after the words it points from
  counts as a pointer and stays; only a `§N` standing as a noun gained its name. That left 6 lines
  in `methodology.md`, 3 in `plugin.md`, 5 in `field-notes.md`, 1 in Appendix O, 2 in
  `guard-changes.md` and about 45 in reviewer memory; `README.md`, `docs/index.md`,
  `worked-example.md`, `CLAUDE.md` and the working agreement had none. Left as written: quoted
  examples of a bare `§N`, `LICENSE §6`, the hook comment on its own `§11` syntax, and ADR bodies.
- 2026-12-15 — Stage 4 checks, on this commit: the consistency hook is clean on every edited doc;
  `uv run zensical build --strict` found no issues.
- 2026-12-15 — Stage 5: the plan is archived after the pre-merge review, which records its run
  here. The stage-number grep still finds the plan skeletons (Appendix D and the scaffold's copy),
  which show a plan's own headings, and the plan-recovery cases in `guards.sh`, which feed it
  them; both are a plan's structure, not a citation.
- 2026-12-15 — review: `/minnel:premerge`, thorough, range de2a0f8..7112cb0, in the desktop app
  (Claude Code 2.1.345, Minnel 0.19.0). `/code-review high` ran first, in the foreground, with 7
  findings; then `minnel:code-reviewer` at high effort. No Critical. Warnings: the rule forbids the
  parenthesised pointers, plan stages and ADR amendments the branch kept (code-review 1, 3 and 4
  together); the changelog line over-claims and is spliced (code-review 5, raised from nit).
  Suggestions: "the D and G skeletons" (code-review 7); the Stage 1 deviation's reason for a
  separate rule file is wrong; plan-recovery misreads a dated `[done …]` (code-review 2,
  pre-existing, out of scope). Code-review 6 rejected. The reviewer took 4 min 1 s and 116,423
  tokens over 40 tool calls; `/code-review` ran inline, with no separate figures.
- 2026-12-15 — review fixes, checked against their findings, no re-run due (a rule file and a
  changelog line taking the suggested wording): the rule states its three allowances (a
  parenthesised pointer, a plan's own stages, an ADR amendment) and its examples follow it; the
  changelog line says no bare `§N` is used as a noun; the hook and a memory note name the
  Appendix D and G skeletons; the Stage 1 deviation gives the true reason for a separate rule
  file. The plan-recovery suggestion is fixed in PR 90. The rule now quotes "Check E" as an
  example of what not to write, a fourth deliberate letter mention.

## Decisions

## Corrections
- 2026-12-15 — retro: 1 escaped of 3 fixes since 3ebf668
