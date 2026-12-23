# Plan: Compare the retro's auto-memory audit with Claude Code's own checks   (approved 2026-12-22)

**Status:** done — all four stages, 2026-12-22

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

## Stage 1 — Run both on one fixture   [done 2026-12-22]
Nothing in the repository or a real memory folder changes; the fixture lives in a scratch folder.

- [x] Build a scratch git repository with a short `CLAUDE.md`, and a memory folder for it holding
      one seeded defect each: a note of about 6 KB; a note naming a path that doesn't exist; two
      notes stating the same fact; a note that contradicts the fixture's `CLAUDE.md`; a note
      naming a flag that doesn't exist; and a clean note as the control.
- [x] Four `MEMORY.md` variants, swapped in one at a time: 201 short lines; 25,300 bytes under
      200 lines; 25,700 bytes under 200 lines; 210 raw lines of which 15 are frontmatter and an
      HTML comment, so 195 load. The two byte sizes find Claude Code's threshold; the last tests
      the stripping.
- [x] Point Claude Code at the folder with `autoMemoryDirectory`, after checking in the memory
      docs which settings files accept it.
- [x] Minnel, deterministic: `plugin/scripts/config-audit.sh --start <fixture> <memory folder>`
      for each index variant.
- [x] Minnel, model-run: `/minnel:retro` headless in the fixture (`claude -p --plugin-dir` with a
      copy of `plugin/`), twice, on Opus 5.6.
- [x] Claude Code, headless first: `claude -p` in the fixture for the start-up warning on stderr,
      for each index variant; then `claude -p "/doctor prompt-audit"`, twice, on Opus 5.6. No
      headless form is documented, so record whether it runs.
- [x] Claude Code, interactive, for whatever headless can't show: the start-up banner, `/status`
      and `/doctor prompt-audit` in a CLI session in the fixture, and whether a desktop app session
      there shows the warning. The maintainer runs these. A surface nobody runs is recorded as
      unchecked.
- [x] Record the Claude Code version, and the tokens and cost of each model-run arm.
- Acceptance: a table in Decisions with each seeded defect and index variant against each arm
  (caught, missed or not run), the surface for each Claude Code result, and the costs.

## Stage 2 — Decide, check by check   [done 2026-12-22]
- [x] For each of the script's four checks (index limit, 5 KB note, dead path, note listing) and
      for the retro's reading of auto-memory notes, choose one:
      - drop: only when Claude Code caught the seeded defect in every run, on every surface
        checked, and the retro makes no proposal from the check's output;
      - align: keep it, and change what it measures to match what Claude Code loads;
      - keep and point: keep it, and name Claude Code's check beside it in the docs;
      - keep: no change.
- [x] Say what a project on a Claude Code older than 2.1.354 loses under each drop.
- Acceptance: the choices and their evidence in Decisions, approved by the maintainer before
  Stage 3. If every choice is "keep", Stage 3 is skipped.

## Stage 3 — Apply the decision   [done 2026-12-22]
- [x] Change what the decision names — files: `plugin/scripts/config-audit.sh` (the check and its
      header comment); `plugin/skills/retro/SKILL.md` (the prune paragraph) and its copy in the
      retro skill's appendix (Appendix L, `docs/appendices/skills-and-commands.md`), with the
      prose above it; `plugin/README.md` (the `config-audit.sh` line); the context architecture's
      memory paragraph in `docs/methodology.md` if the stance changes; `docs/field-notes.md` for
      the version detail (2.1.354, 2.1.283), dated; `CHANGELOG.md` `[Unreleased]`.
- [x] `plugin/scripts/tests/guards.sh`: each changed behaviour gets a case that fails without it,
      checked with `plugin/scripts/tests/mutate.sh`; the mutants and results go in Deviations.
- [x] `git grep` the old wording ("200 lines or 25 KB", "auto-memory index") and fix every copy.
- [x] Run the Definition of Done's commands that apply and record each with its commit in
      Deviations: `plugin/scripts/tests/all-awks.sh`, `claude plugin validate plugin`,
      `claude plugin validate .`, and `uv run zensical build --strict` when a published doc
      changed. If what the audit prints changes, one live `/minnel:retro` run on the fixture, with
      the Claude Code version.
- Acceptance: `/minnel:accept` passes; the consistency hook's drift check is clean on the retro
  skill's appendix copy.

## Stage 4 — Review and close   [done 2026-12-22]
- [x] `/minnel:premerge` on the branch: thorough if a script changed, light if only prose (the
      skill proposes the depth).
- [x] Add a backlog item for the wider comparison if Stage 1 showed one is worth it; set the
      backlog's Now to none; archive the plan.
- Acceptance: no Critical findings outstanding; the backlog's Now reads none.

---

## Deviations
- 2026-12-22, Stage 1 — ran in the planning session on Fable 5.2, not Opus 5.6. The model-run arms
  themselves ran on Opus 5.6.
- 2026-12-22, Stage 1 — a headless run printed no start-up warning on stderr, so Claude Code's
  side of the index variants was read from the session: a headless session on Haiku 5.5 was asked
  to quote any notice in its context about the index. One run per variant, two for the 210-line
  one. Four variants were added (25,000, 25,001, 25,002 and 24,900 characters) to find the unit.
- 2026-12-22, Stage 1 — `/doctor prompt-audit` ran headless, so it needed no interactive run. The
  maintainer started an interactive CLI session on the 201-line index after the stage closed and
  ran `/status` in it, then opened a desktop app session on the same index; the results are in
  Decisions.
- 2026-12-22, Stage 1 — every headless run was started from a desktop app session, so each was a
  child session. Auto memory loaded in all of them.
- 2026-12-22, Stage 3 — ran in the same session on Fable 5.2, not Opus 5.6.
- 2026-12-22, Stage 3 — ten index variants were added before the script changed, to learn which
  frontmatter and comment shapes Claude Code drops (Decisions). The script treats as a fence only
  what was probed, a line that starts with three backticks.
- 2026-12-22, Stage 3 — `docs/methodology.md` keeps "200 lines or 25 KB" for the load limit, as
  Claude Code's docs put it, and gains a pointer to the field note on how it is counted.
  `plugin/README.md` names no limit and is unchanged.
- 2026-12-22, Stage 3 — mutants of `plugin/scripts/config-audit.sh` on 92fae7f, all 16 caught:
  - `LC_ALL=C tr -d '\200-\277' | ` removed;
  - `chars=$((chars - 1))` removed;
  - `"$chars" -gt 25000` to `25001`, and `"$lines" -gt 200` to `201`;
  - `lines=$(loads "$idx"` and `chars=$(loads "$idx"`, each to `cat "$idx"`;
  - `if (line[1] == "---")` to `if (1)`;
  - `{ i = j + 1; break }` to `{ break }`;
  - `if (line[j] == "---")` to `if (line[j] == "---" || j == NR)`;
  - the fence line, `if (s ~ /^```/) fence = !fence`, removed;
  - `!fence && substr(s, 1, 4) == "<!--"` to `!fence && index(s, "<!--")`;
  - `substr(s, 1, 4) == "<!--"` to `substr(s, 1, 4) == "<!-x"`;
  - `if (k) break` to `if (k || j == NR) break`;
  - `if (j <= NR) {` to `if (1) {`;
  - `if (tail ~ /[^ \t]/) print tail` removed, and its test `tail ~ /[^ \t]/` to `1`.
- 2026-12-22, Stage 3 — checks on 92fae7f. `plugin/scripts/tests/all-awks.sh` passed: 562 cases
  under each of BSD awk 20200816, mawk 1.3.4 and gawk 5.4.2, in 2 min 52 s.
  `claude plugin validate plugin` and `claude plugin validate .` passed with nothing to report.
  `uv run zensical build --strict` found no issues, and the built pages hold the new field-note
  anchor and both links to it. The consistency hook printed nothing on any changed file.
- 2026-12-22, Stage 3 — live run on 92fae7f's plugin: `/minnel:retro` headless (Claude Code
  2.1.354, Opus 5.6) on the fixture with a 150-line index of 25,004 characters. It proposed "Trim
  `MEMORY.md` (150 lines, 25,003 characters, just past what loads)" and wrote nothing. Not run in
  an interactive CLI session or the desktop app.

- 2026-12-22, Stage 4 — pre-merge review, first run: range `4ae50b7..57bb90d`, thorough.
  `/code-review high` ran in the session, so it has no duration or token count of its own; it
  raised two findings. The reviewer took 12 min 52 s and 123,540 tokens. Outcome: no Critical,
  five Warnings, two Suggestions. It confirmed `/code-review`'s emoji finding as a Warning and
  rejected the other (a first-line `---` rule): Claude Code drops that block too.
  - Warnings: an emoji counted once where Claude Code counts two; blank lines Claude Code leaves
    out were counted; indented comments, two comments on a line and `~~~` fences differed; three
    docs said the audit matches Claude Code; three mutants outside the author's list survived.
  - Suggestions: record the first-line `---` behaviour in the field note; reword the appendix's
    "the part that loads ... passes".
- 2026-12-22, Stage 4 — the fix (this commit). `loads` was rewritten from the probes in Decisions,
  the character count adds one for each four-byte character, and the field note, the appendix
  and the changelog now state the rules and where the script can still differ. Both Suggestions
  are taken. The reviewer's three survivors are caught: `i = j + 1` to `i = j` no longer exists,
  and the `fenceend`, `mbover` and `comodd` cases pin the other shapes.
- 2026-12-22, Stage 4 — mutants of `plugin/scripts/config-audit.sh` on this commit, all 57
  caught, in 6 min 15 s at 8 jobs:
  - counting: `LC_ALL=C tr -d '\200-\277' | ` removed; `'\200-\277'` to `'\200-\377'`;
    `chars=$((chars + wide))` removed; `'\360-\367'` to `'\340-\367'`; each `-gt` limit raised
    by one, and to `-ge`; `loads "$idx"` to `cat "$idx"` in each of `lines`, `chars` and `wide`;
  - frontmatter: `line[1] ~ /^---[ \t]*$/` to `line[1] == "---"`, to `1` and to
    `line[1] ~ /^---/`; `j = 2` to `j = 3`; `index(line[j], "---")` to `(line[j] == "---")`; the
    closing block to `{ i = j + 1; break }` and to `{ i = j; break }`;
  - fences: the closing test removed, and to `s ~ /^[`~]/`; the `~~~` alternative removed;
    `/^```/` to `/```/`; `item = 0` and `text = 0` each removed from the opening line;
  - comments: `sub(/^ ? ? ?/, "", c)` removed, and to `sub(/^ */, "", c)`; the drop condition to
    `(!ind)` and to `(item ? ind < item : !text)`; `ind < item` to `ind <= item` and to `1`;
    `!text` to `1`; `t = substr(c, 5)` to `t = c`; `if (k) break` to `if (k || j == NR) break`;
    `if (j <= NR) {` to `if (1) {`; `item = 0` and `text = 0` each removed after a dropped
    comment; the further-comments loop to `if (0)`; `a + b + 6` to `a + b + 5`; the tail test to
    `0` and to `1`; the empty-lines loop removed, and its test to `line[i + 1] !~ /[^ \t]/`;
  - lists and paragraphs: `item = 2` to `1` and to `3`; the numbered branch to `else if (0)`,
    and its `index(s, " ")` to `2` and to `4`; `item = 0` removed from the text branch;
    `text = (s !~ /^#/)` to `1` and to `0`; `else text = (s ~ /[^ \t]/)` removed, and to `1`;
  - trimming: each of the two blank-line loops removed; each of the two `sub` calls removed;
    the final `printf` to `print out[i]`.
- 2026-12-22, Stage 4 — checks on this commit. `plugin/scripts/tests/all-awks.sh` passed: 593
  cases under each of BSD awk 20200816, mawk 1.3.4 and gawk 5.4.2, in 3 min 45 s.
  `claude plugin validate plugin` and `claude plugin validate .` passed with nothing to report.
  `uv run zensical build --strict` found no issues, and the built pages keep the field-note
  anchor and both links to it. The consistency hook printed nothing on any changed file. The
  audit's output keeps its format, so no second live `/minnel:retro` run was made.
- 2026-12-22, Stage 4 — pre-merge review, re-run: range `57bb90d..0ddc9a6`, thorough.
  `/code-review high` ran in the session and found no important issues. The reviewer took
  10 min 20 s and 115,592 tokens. Outcome: no Critical, three Warnings, three Suggestions.
  - Warnings: a `<!-->` or `<!--->` line made the script drop everything down to the next `-->`;
    the docs named two shapes where the script can differ and probes found nine more; sixteen
    mutants outside the author's list survived.
  - Suggestions: match three of those shapes in `loads`; tighten the field note's "sits under a
    list item"; name CRLF in the script's comment.
  This was the branch's one re-run, so the fix below was checked against each finding here.
- 2026-12-22, Stage 4 — the second fix (this commit). `<!-->` and `<!--->` close on their own
  line or never. The script's comment and the field note say what the script tracks, name the
  eight shapes where it differed (Decisions) and give the count: 69 of 77 indexes. Eleven cases
  pin what the surviving mutants showed unpinned. The first Suggestion is declined, for the
  reason under the Decisions table; the other two are taken.
- 2026-12-22, Stage 4 — mutants of `plugin/scripts/config-audit.sh` on this commit: the 57
  above, with one changed and one dropped, and 18 more, 74 in all; 73 caught and one caught by
  timeout, in 12 min 3 s at 8 jobs.
  - Changed: `if (j <= NR) {` is now `if (k) {`, mutated to `if (1) {`. That makes
    `if (k) break` to `if (k || j == NR) break` equivalent, so it is off the list: leaving the
    loop on the last line with no `-->` found keeps the comment either way.
  - New: `last = (c ~ /^<!---?>/) ? i : NR` to `last = NR`, to `last = i` and with `-?`
    removed; `/^[-*+] /` to `/^- /`, to `/^[-*] /` and to `/^[-+] /`; `[.)]` to `[.]`;
    `[0-9]+` to `[0-9]`; `item = index(s, " ")` to `item = 3`; the tail rebuilt without
    `substr(tail, 1, a - 1)`; the further-comments `while` to `if`; `for (j = 2; j <= NR` to
    `j < NR`; `[ \t]` narrowed to a space in the frontmatter opener, each trim and each
    blank-line loop.
  - Caught by timeout: the empty-lines loop without `i < NR`. It never ends on an index whose
    last line is a dropped comment, alone at one job too (261 s).
  - No case, by reason: `[ \t]` narrowed to a space in `/^[^ \t]/`, the tail test and
    `else text` (Claude Code was not probed with tabs there, and the first changes no result);
    `'\360-\367'` to `'\360-\377'` (bytes F8 to FF don't occur in UTF-8).
- 2026-12-22, Stage 4 — checks on this commit. `plugin/scripts/tests/all-awks.sh` passed: 604
  cases under each of BSD awk 20200816, mawk 1.3.4 and gawk 5.4.2, in 3 min 48 s.
  `claude plugin validate plugin` and `claude plugin validate .` passed with nothing to report.
  `uv run zensical build --strict` found no issues, and the built pages keep the field-note
  anchor and both links to it. The consistency hook printed nothing on any changed file.
- 2026-12-22, Stage 4 — close. The backlog gains an item for the wider comparison: in Stage 1's
  runs the prompt audit raised two contradictions between rule files that the retro didn't, and
  it reads skills, commands and subagents. The second fix had no review run of its own, as the
  re-run rules allow; `/minnel:accept` passed on it.

## Decisions
- 2026-12-22 — Stage 1 results, Claude Code 2.1.354. The fixture was a one-commit project with a
  12-line `CLAUDE.md` and a memory folder of seven notes. No run wrote to either.

  Index variants. "Flagged" is `config-audit.sh`; "warned" is a `WARNING: MEMORY.md is …` notice
  in a headless session's context, such as "MEMORY.md is 201 lines (limit: 200). Only part of
  it was loaded".

  | `MEMORY.md` | Script | Claude Code |
  | --- | --- | --- |
  | 9 lines, 543 bytes | not flagged | not warned |
  | 201 lines | flagged | warned |
  | 210 lines, 195 after frontmatter and a comment | flagged | not warned |
  | 24,900 characters (25,196 bytes) | flagged | not warned |
  | 25,000 characters (25,296 bytes) | flagged | not warned |
  | 25,001 characters (25,297 bytes) | flagged | not warned |
  | 25,002 characters (25,298 bytes) | flagged | warned |
  | 25,004 characters (25,300 bytes) | flagged | warned |
  | 25,404 characters (25,700 bytes) | flagged | warned |

  An interactive CLI session on the 201-line index (2.1.354, Sonnet 5.6) also printed a warning
  under the start-up banner: "Auto-memory's MEMORY.md is over 200 lines · the end won't load · ask
  Claude to move detail to topic files". The headless runs printed none. `/status` in that
  session listed the same warning under "System diagnostics" on its Status tab. A desktop app
  session on the same index reported, when asked, that the index in its context was 201 lines,
  one over the limit, with the last line cut off: the notice reaches Claude there too. The app
  (19.39161.7) showed the maintainer no warning.

  So Claude Code counts characters, not bytes, against a limit of 25,000 (it prints the limit as
  24.4KB), leaves a final newline out of the count, and counts lines after it strips frontmatter
  and an HTML comment. The script counts raw lines and bytes, and flagged four indexes that load
  whole. An index line in Claude Code's own format holds an em-dash, three bytes for one
  character, so the two measures differ on an ordinary index.

  Seeded defects, two runs of each model-run arm on Opus 5.6:

  | Defect | Script | `/minnel:retro` | `/doctor prompt-audit` |
  | --- | --- | --- | --- |
  | Note over 5 KB | flagged | trim proposed, 2 of 2 | no finding |
  | Path that doesn't exist | flagged | delete proposed, 2 of 2 | no finding |
  | Two notes, one fact | not its job | merge proposed, 2 of 2 | no finding |
  | Note contradicts `CLAUDE.md` | not its job | delete proposed, 2 of 2 | finding, 2 of 2 |
  | Flag that doesn't exist | not its job | delete proposed, 2 of 2 | finding, 2 of 2 |

  `/doctor prompt-audit` put the first three notes outside its audit in both runs, as saved facts
  and not instructions. One run remarked on all three in a closing line without making them
  findings.

  | Run | Cost | Duration | Turns | Cache read | Cache write | Output |
  | --- | --- | --- | --- | --- | --- | --- |
  | Retro 1 | $0.44 | 29 s | 23 | 185,295 | 40,775 | 3,706 |
  | Retro 2 | $0.42 | 26 s | 18 | 186,701 | 39,527 | 3,295 |
  | Prompt audit 1 | $1.32 | 73 s | 26 | 542,046 | 127,961 | 9,224 |
  | Prompt audit 2 | $1.28 | 81 s | 26 | 397,870 | 124,342 | 10,278 |

  Both arms also read the user-level configuration, so neither cost is for auto memory alone, and
  a headless run refused some reads there (7 in each retro run, 11 in each prompt audit). The
  prompt audit covers skills, commands and subagents as well, which the retro doesn't.

- 2026-12-22 — Stage 2 choices, approved by the maintainer. Nothing is dropped, so a project on
  an older Claude Code loses nothing.
  - Index limit: align. The script measures what loads, as Claude Code does: characters, less a
    final newline, and lines, after frontmatter and block comments are dropped. It stays because
    the retro proposes its trim from the flag and can't read Claude Code's warning, which the
    desktop app doesn't show the user either.
  - Note over 5 KB, path that doesn't exist, note listing: keep. Claude Code raised neither
    defect, and the listing feeds the retro's reading.
  - The retro's reading of the notes: keep and point. It proposed a change for all five defects
    where the prompt audit raised two. The field notes gain a dated paragraph on what Claude
    Code's warning and prompt audit cover.
- 2026-12-22 — what Claude Code 2.1.354 drops before it measures the index, from ten more
  variants, each over a limit only if the shape counts. One headless run on Haiku 5.5 for each.

  | Shape in `MEMORY.md` | Counted |
  | --- | --- |
  | Frontmatter from the first line: its lines, and its characters | no |
  | A `---` pair below the first line | yes |
  | A comment block that starts a line | no |
  | One-line comments on lines of their own | no |
  | A comment inside a code fence | yes |
  | A comment indented two spaces, under a list item (see the next entry) | yes |
  | A comment inside a line | yes |
  | A comment that is never closed | yes |
  | Text after a comment's `-->` | yes, as a line |

  After the change the script flags the same 10 of the 19 fixture indexes that Claude Code warned
  on, under BSD awk, mawk and gawk.
- 2026-12-22 — what the review's probes added, from 37 more variants (one headless run on Haiku
  5.5 for each, most over 200 lines so the warning states the count). Claude Code 2.1.354:

  | Shape in `MEMORY.md` | Counted |
  | --- | --- |
  | An emoji | as two characters |
  | A `---` first line, any text, a later `---` line | no, none of it |
  | A `---` first line with spaces after it; empty frontmatter | no |
  | A `----` first line | yes: no frontmatter opens |
  | Frontmatter whose text holds `---` inside a line | ends there: the rest of the line counts |
  | Blank lines, or lines of spaces, at either end | no |
  | Spaces before the first line and after the last | no |
  | Empty lines after a dropped comment | no |
  | A line of spaces after a dropped comment; a blank line before one | yes |
  | Two comments on one line | no |
  | A `<!-->` line | yes |
  | A comment inside a `~~~` fence, also with a ``` line inside it | yes |
  | A comment after a ``` fence closes; after a line with ``` inside it | no |
  | A comment indented one space under a `- ` item, or two under a `1. ` item | no |
  | A comment indented as far as its list item's text, also after a blank line | yes |
  | An indented comment that starts the file, or follows a heading or a fence | no |
  | An indented comment after a blank line outside a list | no |
  | An indented comment after a line of text outside a list | yes: it continues the paragraph |
  | An indented comment after a dropped comment | no |
  | A comment indented four spaces | yes |

  The script now gives Claude Code's result on all 56 fixture indexes under BSD awk, mawk and
  gawk: the same 40 flagged, with the line count Claude Code's warning states wherever it states
  one. Not probed, and not handled: an indented fence or list, a list item whose text starts more
  than one space after its marker, and CRLF line endings.
- 2026-12-22 — what the re-run's probes added, from 21 more variants, each run again here on
  Haiku 5.5. The script gives Claude Code's count on 13 of them, the first only since the fix:

  | Shape in `MEMORY.md` | Claude Code |
  | --- | --- |
  | A `<!-->` line with a `-->` on a later line | counts every line between |
  | `<!--> text -->` on one line | drops it |
  | A comment indented one space under a `*` or `+` item | drops it |
  | A comment indented two spaces under `1)`, or three under `10.` | drops it |
  | Three comments on one line | drops them |
  | Text between two comments on one line | keeps the line |
  | A comment on the last line | drops it |
  | Frontmatter closed on the last line | drops it all: no warning |
  | A tab after the opening `---`; a tab line at the top; tabs at either end | not counted |

  It differs on eight, by one line on the first seven:

  | Shape in `MEMORY.md` | Script | Claude Code |
  | --- | --- | --- |
  | A comment inside a `<details>` block | 212 | 213 |
  | A `***` rule, then a comment indented two spaces | 212 | 211 |
  | A four-backtick fence holding a three-backtick line and a comment | 213 | 214 |
  | A three-backtick fence, a `js` line after three more, a comment | 213 | 214 |
  | A line that opens with a three-backtick code span, then a comment | 212 | 211 |
  | `#tag text`, then a comment indented two spaces | 211 | 212 |
  | A list item, `plain text`, then a comment indented one space | 212 | 211 |
  | CRLF line endings: frontmatter and 199 rows | 202, flagged | no warning |

  The script's comment and the field note name these. They stay unhandled: each needs more of
  Markdown's block rules than the script has, for a comment's lines in a shape an index seldom
  holds.

## Corrections
- 2026-12-23 — retro: 2 escaped of 5 fixes since 0f57410, up to the next plan at 11f3007;
  92fae7f repairs 8001c25, cd013d8 repairs be5b9b9
