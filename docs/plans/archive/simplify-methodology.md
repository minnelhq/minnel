# Plan: simplify the methodology   (approved 2026-12-02)

**Status:** done (2026-12-02) — the methodology is 7,242 words, from 8,977 (prose about 6,000;
the whole-file target of 6,000 was missed), version-dependent detail is in
`docs/field-notes.md`, and the worked example traces 0.15.0's doctor fix. Stage 6 joined
mid-plan. Merged as #74.

## Goal
Cut `docs/methodology.md` from 8,977 words to about 6,000 without renumbering §1–§11 or changing
their headings. Each repeated fact keeps one home, and any other mention becomes a clause with a
`§N` or appendix pointer. Version-observed Claude Code behaviour moves to a new dated page,
`docs/field-notes.md`. No prose paragraph runs past 200 words. Stage 6, added at the
maintainer's request, replaces the worked example's task with one a reader can follow cold.

## Out of scope
- Renumbering or retitling sections, and splitting the document in two.
- Rewriting the appendices, beyond moving in a fact that exists only in the methodology.
- Changing what any section recommends.

---

## Stage 1 — persist and map   [done]
- [x] Write this plan; point the backlog's Now at it
- [x] Record the baseline word count per section (below)
- [x] Map each repeated fact to its home (below)
- Acceptance: the map covers each repetition the review found; the backlog names this file.

Baseline (`wc -w`-style count per `##` section, 2026-12-02): operating principle 195, §1 1,437,
§2 461, §3 592, §4 578, §5 282, §6 681, §7 380, §8 1,366, §9 1,025, §10 940, §11 943; total
8,977. Longest prose paragraph: 270 words (§8, "Order the backlog Now, Next, Later…").

| Fact | Home | Others become a pointer |
|---|---|---|
| Guards: what they block, tripwire not sandbox | §6 | §9's git-guard bullet; §11 keeps hooks as an attack vector and folder trust |
| Review subagent, re-runs, recorded runs | §7, short; mechanics in Appendices A and E | §2's table row and paragraph, §10 |
| Memory hygiene | §1 | §7's "living spec" bullet |
| Retro | §8 | §2, §7, §10 |
| `/wrap` and session close-out | §9 | §3, §8, §10 |
| `bypassPermissions` | §5 | §11 |
| Ritual list | §10's table and diagram | §10's "Codify the rituals" list and the spine paragraph |
| Backlog grouping, release mechanics | Appendices F, M, P | §8 keeps Now–Next–Later and promising only Next |
| Changelog mechanics | Appendices H, M, Q | §8 keeps curated-not-generated and the three records |
| Plan-recovery hook detail | Appendix C | §3 keeps one sentence |

## Stage 2 — one home per fact   [done]
- [x] Apply the map; keep each section's claim
- Acceptance: each row's non-home mentions are a clause and a pointer; nothing a reader needs
  exists only in a cut sentence (list cut sentences and where each now lives in Deviations).

## Stage 3 — field notes   [done]
- [x] Create `docs/field-notes.md`: a "Last updated" subtitle, notes grouped by the § they
      support, each dated with the Claude Code version it was observed on
- [x] Move in: §1's user-rule loading, Tool Search settings and agent memory in a worktree; §5's
      aliases and model IDs; §6's worktree hook paths; §9's desktop Worktree option,
      `.worktreeinclude` notes and shared-checkout recovery; §10's positional arguments
- [x] Link each § to its notes; add the page to `mkdocs.yml`'s nav, the house-voice scope,
      `docs/index.md` and `README.md` where they list the docs
- Acceptance: `grep -c '(observed' docs/methodology.md` is 0; the site builds with the page in
  its nav.

## Stage 4 — tighten prose   [done]
- [x] Every prose paragraph under 200 words; §1's table cells a clause each
- Acceptance: an awk pass over prose paragraphs finds none over 200 words; the total is about
  6,000.

## Stage 5 — carriers and records   [done]
- [x] `git grep` each moved or cut claim by its words and its stance; retarget references,
      `.claude/rules/guard-changes.md` among them
- [x] Update the reviewer notes that cite moved text
- [x] "Last updated" dates; CHANGELOG Unreleased; delete the backlog's Later item on moving the
      version-observed notes
- Acceptance: the consistency hook is silent on each edited file; the site builds.

## Stage 6 — a clearer worked example   [done]
- [x] Replace `docs/worked-example.md`'s task (a third check in this repository's consistency
      hook, which needs the hook's internals to follow) with 0.15.0's doctor fix: the doctor
      reported the local installs while the desktop app ran an older synced copy
- [x] Trace it through the loop from its real artefacts: the archived 0.15.0 plan (Stage 2's
      cases, Stage 4, the Deviations' runs, mutants, live runs and review findings), commit
      b935999, the Corrections (PR #72) and the retro's fixes (PR #73)
- [x] `git grep` for pointers to the old example (its title, "link-resolution", Check C) and fix
      them; CHANGELOG `Changed` line
- Acceptance: each claim matches the artefact it cites; the consistency hook is silent; the site
  builds.

## Stage 7 — review and PR   [done]
- [x] Record the checks; run `minnel:code-reviewer`; open the PR
- Acceptance: every Definition of Done item passes or is pending until merge.

## Deviations
- Stage 2: the cuts left the methodology at 8,172 words. Cut sentences and where each fact now
  lives: §2's review grain and retro cadence (§7, §8); §3's pointer and recovery-hook detail
  (`docs/plugin.md`'s plan-recovery item, Appendix C); §7's re-run and recorded-run mechanics
  (Appendices A and E); §8's release grouping, tag and changelog mechanics (Appendices F, H, M, P,
  Q) and `/doctor prompt-audit` (Appendix L); §9's git-guard detail (§6, `docs/plugin.md`); §10's
  ritual list and spine paragraph (§10's table and diagram); §11's guard list and
  `bypassPermissions` (§5, §6).
- Stage 3: §10's positional arguments (`$0`, `$1`) were cut, not moved: they are documented
  syntax, not version-dependent behaviour. §9 keeps a sentence and a link for each moved note; the
  CLI's `-w` flag went with the desktop default to "Worktree defaults".
- Stage 4: the total is 7,220 words, not about 6,000. The 6,000 estimate was set against the
  whole-file count; prose is now 5,964 words, and tables (1,037) and diagrams (211) make up the
  rest. Cutting further would drop claims. Per section: operating principle 207, §1 1,084, §2
  407, §3 398, §4 556, §5 244, §6 604, §7 292, §8 970, §9 712, §10 805, §11 844. Longest prose
  paragraph: 169 words (§10, "Skills vs commands").
- Recorded runs, on 1d80cda's tree: `.venv/bin/zensical build --strict` "No issues found";
  the consistency hook silent on every edited Markdown file; `grep -c '(observed'
  docs/methodology.md` 0; every `field-notes.md#…` anchor the methodology links exists in the
  built page. The field-notes page checked in the browser pane at desktop width and 375 px.
  `plugin/` is untouched, so all-awks and the plugin validations don't apply.
- Stage 6: the old example's fenced `does/not/exist.md` went with it, so the DoD's site-build
  item, `mkdocs.yml`'s link-checking comment and the reviewer's doc-site note no longer name it;
  ADR 0002 keeps it as a record. The reviewer's note on the worked example now names the
  artefacts the new one cites. Each claim was checked against them: Stage 2's three cases, the
  ten `guards.sh` cases, the mutants, the review's four Warnings and four suggestions (W1 and
  S2 are the two it describes), the re-run confirming all eight, and the two Corrections.
- Stage 7 — the first review (main to 52147bb) found two Critical, five Warnings and seven
  suggestions; all fourteen applied. C1: the doctor bug was on the backlog (569b5c5 added it with
  Stage 4); the section is retitled and says so. C2: the copy-loading results are in
  `docs/plugin.md`, not the field notes. W1: the plan was closed with the release (f0eb976) and
  `/wrap` added the Corrections later (#72). W2: this branch merges after #72 and #73, then
  rebases (CHANGELOG and the reviewer's MEMORY.md conflict with #73). W3: the mutation rule is
  this repository's DoD, per behaviour. W4: §7 keeps "while the files they check are unchanged".
  W5: §1 keeps pruning a memory a correction contradicts. S1: the `.worktreeinclude` note
  separates what the docs say from what was observed. S2–S5: the example's Explore, design, WARN
  sample and review count follow their sources. S6: the CHANGELOG says each repeated fact has one
  home. S7: §2 keeps that the review runs before the last task's Accept.
- Stage 7 — rebased onto `main` after #73 and #72 merged (9302869). The commits above keep
  their old hashes; on `main` they are e2a46ca → 60f11b8, 1d80cda → d262344, 52147bb → f843cf2,
  df00c02 → 50c697b and c9c382a → 0afabc6. `CHANGELOG.md` and the reviewer's `MEMORY.md`
  conflicted with #73: Unreleased keeps both sets of entries, and the index keeps #73's
  docs-fetch line beside this branch's concurrency line. Runs on this commit:
  `.venv/bin/zensical build --strict` "No issues found"; the consistency hook silent on every
  Markdown file the branch changes. The worked example's sources are now on `main`: the
  Corrections in the archived 0.15.0 plan, and the doctor description, plugin doc and DoD step
  from #73.
- Stage 7 — the re-run (52147bb to df00c02), the branch's one, found no Critical or Warning and
  confirmed the thirteen fixes made in text. Its two suggestions, checked by the author: the
  worked example's paragraphs are reflowed (a word diff shows only line breaks changed); its
  `/wrap` sentence stays, since this session ran `/minnel:wrap`, which wrote #72's Corrections.
- Stage 7 — runs on df00c02: `.venv/bin/zensical build --strict` "No issues found"; the
  consistency hook silent on `docs/worked-example.md`, `docs/methodology.md`,
  `docs/field-notes.md`, `CHANGELOG.md` and this plan. The methodology is now 7,242 words.
- Stage 6 — runs on 52147bb: `.venv/bin/zensical build --strict` "No issues found"; the
  consistency hook silent on `docs/worked-example.md`, `CHANGELOG.md`, this plan and the DoD.
- Stage 7 — merged as #74 (e6210cd) after #72 and #73.

## Decisions
- 2026-12-02: trim in place rather than split the document or only tighten its prose; about 230
  `§N` references point into §1–§11.
- 2026-12-02: operational detail goes to a new field-notes page, not `docs/plugin.md` (most of it
  is about Claude Code, not the plugin) or the appendices (it would scatter).
- 2026-12-02: the worked example traces 0.15.0's doctor fix, a real script change with tests,
  rather than an invented app task (its artefacts would be made up) or a rewrite of the
  link-check task; it joins this branch so one review covers both.

## Corrections
- 2026-12-02, release 0.15.1 — Claude called the release branch trivial, but `CHANGELOG.md` and
  `plugin.json` sit outside the working agreement's trivial list; Claude caught it before merge.
- 2026-12-02, release 0.15.1 — shortening the cut's entries moved one from Changed to Fixed
  against 41a18c3's body, dropped a clause the #74 review asked for, and left a colon with no
  answer after it; the reviewer caught all three.
- 2026-12-02, release 0.15.1 — `.claude/rules/guard-changes.md` said the has-run paragraph in
  `docs/plugin.md` gives "the release it arrived in" for each guard, which it doesn't; the
  reviewer caught it.
- 2026-12-02, release 0.15.1 — the PR record gave the reviewer's re-run range as
  `aeb0d94..ddd8da0`, which leaves out aeb0d94; the reviewer caught it.
- 2026-12-02, release 0.15.1 — three backlog items joined 0.15.1 after the cut, at the
  maintainer's request, where `/release` says to fold every change in and cut once.
