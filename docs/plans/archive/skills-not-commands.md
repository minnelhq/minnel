# Plan: rituals are skills, not commands   (approved 2026-12-30)

**Status:** done (2026-12-30) — the methodology teaches rituals as skills. Its skills section
(§10) is titled "Skills and rituals", Appendices J to N, P and R show each ritual as the
plugin's `SKILL.md` in `docs/appendices/skills.md`, the consistency hook compares those copies
whole, and `/code-review` is called a bundled skill. The four reworded plugin sentences have
had no live run. Not merged yet.

## Context

Claude Code has merged custom commands into skills. Its docs (read 2026-12-30, Claude Code
2.1.358) call a `.claude/commands/` file "the older format", say it still works, and tell
authors to write new ones as skills. Minnel's plugin already ships its rituals as skills, but the
methodology still teaches the old model:

- §10 is titled "Skills and commands", introduces commands as a second primitive, and defines one
  as a file in `.claude/commands/`. One paragraph of it states the merge.
- Appendices J to R show each ritual as `.claude/commands/<name>.md`, under a heading that calls
  it a command, in a file named `skills-and-commands.md`.
- The consistency hook's drift table, one rule, the site's navigation and several
  cross-references carry those names.
- Eleven sentences call `/code-review` "built-in". Claude Code's commands reference marks it a
  bundled skill, with `/review` its alias.

Agreed on 2026-12-30: reword, convert the drop-ins and rename, as one change on a new branch.
§10 becomes "Skills and rituals". The appendix file becomes `docs/appendices/skills.md`. Each
appendix copy matches the plugin's `SKILL.md` exactly. Added at review of this plan: the
"built-in" wording comes into scope.

## Goal

A reader of the methodology learns one primitive, the skill, in two uses: procedures Claude picks
up, and rituals you start by name. Someone who copies Appendix J gets a `SKILL.md`, the same file
the plugin ships. No file in the repository tells a reader to write a command file.

## Design

- **§10's shape stays**: skills first, then the rituals, the table and chart, who drives, and
  "not a subagent". Only the framing changes. "Skills vs commands: who drives" becomes "Who
  drives a skill", and keeps one sentence saying command files are the older format and still
  load, with the link to Claude Code's skills page.
- **Adopters with command files** get one sentence: a ritual copied earlier into
  `.claude/commands/` keeps working, and moves to `.claude/skills/<name>/SKILL.md` when next
  edited.
- **Appendix copies equal the plugin's files.** Each block gains the plugin's `name` and, where
  it has one, `argument-hint`. The hook's `drop_skill_keys` rule goes, so its seven rows compare
  whole files with no intended difference.
- **Appendix L's copy instruction** follows the guide's: put `config-audit.sh` in the skill's
  folder and change `${CLAUDE_PLUGIN_ROOT}/scripts/` to `${CLAUDE_SKILL_DIR}/`. A probe confirms
  the substitution before the appendix says so.
- **Appendix J gains one sentence** on Claude Code's built-in `/plan`: a project skill named
  `plan` replaces it in a terminal session, so name the folder otherwise to keep both. The guide
  already says this of a copied skill.
- **The old appendix address redirects.** It is published, so `mkdocs.yml` gets one line. Anchors
  inside the page change with the headings; no file in the repository links to one.
- **`/code-review` is a bundled skill, not a built-in.** All eleven sentences change: one in
  §10, one in the guide, three in Appendix R with two in the plugin's `premerge` skill, and two
  in Appendix A with two in the plugin's `code-reviewer` agent. Each appendix sentence changes
  with its plugin copy, which the hook's drift check enforces.
- **What keeps "built-in".** `/plan` and `/security-review`, which the commands reference lists
  as built-in commands, and the Explore and Plan subagents. The shell-command uses of "command"
  are correct and stay.
- **Under `plugin/`, only those four sentences change**, in two files. The drop-ins move to
  match the plugin, not the reverse.

## Out of scope

- The text of any ritual. Only frontmatter keys and the path above each block change.
- `templates/CLAUDE.template.md` and the scaffold's copy: "older-format commands in
  `.claude/commands/`" is correct. So is the retro's list of folders it audits.
- Every shell-command use of "command", and the commands Claude Code's reference lists as
  built-in.
- Dated records in the field notes, released changelog entries, archived plans and ADR bodies.
  ADRs 0001 and 0004 each get a dated amendment in the status line.
- A live test of the `/plan` clash. The sentence cites the docs, as the guide's does.

## Branch

One branch, `refactor/skills-not-commands`, and one pull request. It starts from
`refactor/split-plugin-doc` (`d7f9753`), which is not merged yet, because this change edits files
that branch changed. If that branch changes after its review, this one rebases, and its review
range is its own commits.

The suggested models are judgements, not from measured runs. Stage 2 moves up if the probe
contradicts the docs. Stage 3 moves to Opus 5.6 if the new §10 sentences are agreed before it
starts.

---

## Stage 1 — names   [done]

Suggested model: Sonnet 5.6. Mechanical, and a grep checks it.

- [x] Retitle §10 "Skills and rituals", following `.claude/skills/add-section/SKILL.md`: `git
      grep` `§10` and update the name beside each hit — `docs/methodology.md` (line 18),
      `docs/plugin.md` (two), and the reviewer's notes that name the section
- [x] `git mv docs/appendices/skills-and-commands.md docs/appendices/skills.md`; its title
      becomes "Methodology appendices — skills"
- [x] Follow the file's name: `mkdocs.yml` (navigation "Skills", one redirect),
      `docs/appendices/README.md`, `.claude/rules/plugin-skills.md` (its `paths`), the left-file
      column of seven rows in `.claude/hooks/docs-consistency.sh`, and two reviewer notes
- [x] ADR 0001: dated amendment in the status line
- [x] Changelog, under Changed
- Acceptance:
  - `git grep -i` for `skills-and-commands`, "skills and commands" and "Skills & commands" finds
    only released changelog entries, archived plans, ADR bodies, the redirect line and this plan.
  - `.claude/hooks/tests/docs-consistency.sh` passes, and `--changed origin/main` reports no
    finding.
  - `uv run zensical build --strict` is clean; the site has `appendices/skills/` and a redirect
    at `appendices/skills-and-commands/`.

## Stage 2 — drop-ins and the hook   [done]

Suggested model: Opus 5.6. The design is settled, with seven copies and a hook to get exactly
right.

- [x] Probe, in a scratch project on the installed Claude Code: a project skill whose
      `allowed-tools` and body name a script through `${CLAUDE_SKILL_DIR}` runs it under
      `claude -p`, and the same skill without the `allowed-tools` line is refused (the control).
      Record the version and both results in Deviations
- [x] Appendices J to R in `docs/appendices/skills.md`: heading "Appendix J — `/plan` skill" and
      so on; the path line becomes `.claude/skills/<name>/SKILL.md`; each block becomes the
      plugin's file; the line above says the plugin ships the same file as `/minnel:<name>`.
      Read each appendix's prose for wording that assumes a command file
- [x] Appendix L's copy instruction and Appendix J's sentence on the built-in `/plan`, as in
      Design
- [x] `.claude/hooks/docs-consistency.sh`: the seven rows take the new marker and `-` for the
      right normaliser; delete `drop_skill_keys` and its comment
- [x] Hand to `minnel:test-writer`: one case in `.claude/hooks/tests/docs-consistency.sh` where
      an appendix copy lacking a frontmatter key the plugin's file has is a finding
- [x] ADR 0004: dated amendment (the appendices no longer show command files)
- [x] Changelog entry extended, the hook's change included
- Acceptance:
  - For each of the seven, the fenced block equals `plugin/skills/<name>/SKILL.md`: the hook's
    drift check passes with no normaliser on those rows.
  - Restoring `drop_skill_keys` makes the new case fail.
  - `git diff <branch base> -- plugin` is empty at the end of this stage.
  - `git grep '\.claude/commands/'` finds only §10's older-format sentence, the template and its
    scaffold copy, the retro's audit list in both places, and history.
  - The hook's tests pass; strict build and `--changed` are clean.

## Stage 3 — wording   [done]

Suggested model: Fable 5.2. It rewrites published guidance and two prompts without changing what
they ask.

- [x] `docs/methodology.md` §10: the lead-in, the rituals paragraph, "the six rituals, with the
      review skill beside them", the table's first header, "Who drives a skill", "A skill is not
      a subagent", the packaging sentence, and the adopters' sentence from Design. Also the three
      sentences outside §10 (the sections overview, the `/wrap` note in §9, the appendices
      pointer)
- [x] `docs/appendices/skills.md` intro, `docs/backlog.md` ("the triage command"),
      `.claude/rules/house-voice.md` ("command definitions")
- [x] "Built-in" to "bundled skill" for `/code-review`, in the eleven sentences Design lists:
      `docs/methodology.md`, `docs/plugin.md`, `docs/appendices/skills.md` with
      `plugin/skills/premerge/SKILL.md`, and `docs/appendices/subagents.md` with
      `plugin/agents/code-reviewer.md`. Then read each summary of the two changed files against
      the new text, as `.claude/rules/plugin-skills.md` asks: the agent's and the skill's
      `description`, the guide's paragraph and the changelog entry
- [x] Check every other "built-in" in the repository against the commands reference, and list
      each in Deviations with what the reference calls it
- [x] List every remaining "command" in the published docs in Deviations, each as shell,
      Claude Code's own term, older format, or dated record
- [x] Changelog entry finished
- Acceptance:
  - §10 asks the same of each ritual as before: who starts it, when, and which set
    `disable-model-invocation`. Checked sentence by sentence against the Stage 1 text.
  - No sentence in the published docs tells a reader to write a command file.
  - `git grep -i 'built-in'` finds `/code-review` nowhere outside history, and each remaining
    hit names something the commands reference or the subagents docs call built-in.
  - `git diff <branch base> -- plugin` shows those four sentences and nothing else, and the
    hook's drift check passes.
  - `plugin/scripts/tests/all-awks.sh` and both plugin validations pass.
  - Strict build and `--changed` are clean.

## Stage 4 — checks and review   [done]

The reviewer keeps the model the project's rules give it.

- [x] The hook's tests, `all-awks.sh`, both plugin validations, the strict build and
      `--changed origin/main` on the final tree, each recorded with its commit
- [x] `/minnel:premerge`. The change touches a hook, so I expect a thorough review, with
      `/code-review high` first: about 10 minutes and $2 to $3, from this session's runs. That
      run is the live use of the reworded `premerge` step, but only if the edited copy is the
      one loaded: I'll say which copy ran, and `CONTRIBUTING.md` says how to load the edited one
- [x] From the built site: the old appendix address redirects, and each link into §10 and the
      appendix from the guide, the README and the appendix index lands where it says
- Acceptance: every Definition of Done item holds, with no Critical finding outstanding. Pushing
  and the pull request wait for the maintainer.

## Challenge

- **Is it worth a hook change for wording?** The wording alone would leave each appendix calling
  a ritual a skill above a command file's path. The hook change is a deletion plus seven rows.
- **Exact copies carry `${CLAUDE_PLUGIN_ROOT}` into Appendix L**, which a reader must edit. That
  is true today; the instruction above the block says how, and the probe checks it.
- **The stricter comparison** means a frontmatter key added to a plugin skill must go in the
  appendix too. That is the point: one text in two places.
- **Deep links to `#10-skills-and-commands` from outside** will open the methodology at its top.
  A redirect can't carry an anchor to a renamed heading.
- **Rewording a prompt can change what Claude does with it.** "Bundled skill" in the `premerge`
  step and the reviewer's description names the same `/code-review`, and may make Claude more
  likely to start it through the Skill tool. The Stage 4 review shows whether the step still
  runs as written.
- **Two unmerged branches stack.** The Branch section says what happens if the first changes.
- **Left open:** the `/plan` clash is stated from the docs, not from a run.

## Verification

Stage by stage as above. End to end before the review: run
`.claude/hooks/tests/docs-consistency.sh`, build the site with `--strict`, open the methodology's
§10 and the appendix page in the browser pane, follow the old appendix address, and diff each of
the seven appendix blocks against its plugin file.

## Deviations
- 2026-12-30, Stage 1 — ran on Fable 5.2, the session's model, not the suggested Sonnet 5.6.
- 2026-12-30, Stage 1 — the name beside §10 changed in twelve places: the heading and the
  sections overview in `docs/methodology.md`, two sentences in `docs/plugin.md`, and eight
  mentions in six of the reviewer's notes, one of which also names the appendix file. The seven
  rows of the hook's drift table changed their file column only; their markers and the
  `drop_skill_keys` rule wait for Stage 2.
- 2026-12-30, Stage 1 — `/minnel:accept` found the changelog line saying Appendices I to R are
  in the renamed file. It holds I to N, P and R; O and Q are in other files. Corrected before
  the commit.
- 2026-12-30, Stage 1 — checks on this commit's tree, macOS:
  `.claude/hooks/tests/docs-consistency.sh` passes 92 cases; `uv run zensical build --strict`
  finds no issues, with the page at
  `appendices/skills/` and `appendices/skills-and-commands/` redirecting to it;
  `.claude/hooks/docs-consistency.sh --changed origin/main` reads 37 files with no finding, and
  the hook itself and `mkdocs.yml` are covered by no check. Nothing under `plugin/` changed.
  The Definition of Done walk passes, review pending.
- 2026-12-30, Stage 2 — ran on Fable 5.2, the session's model, not the suggested Opus 5.6.
- 2026-12-30, Stage 2 — the probe, on Claude Code 2.1.358, macOS: a scratch project with two
  project skills, each with a script in its own folder and a body that runs it as
  `${CLAUDE_SKILL_DIR}/hello.sh one`. Each ran under `claude -p` on Haiku, with project settings
  only and no one to answer a permission prompt. The skill whose `allowed-tools` is
  `Bash(${CLAUDE_SKILL_DIR}/hello.sh *)` ran the script and returned its output. The control,
  the same skill without that line, was refused, and the refused call named the script by its
  full path in the skill's folder. So Claude Code substitutes the variable in the body and in
  `allowed-tools`, as its skills docs say.
- 2026-12-30, Stage 2 — the hook's new cases, written by `minnel:test-writer`: four, two for
  each key the old rule ignored (`name`, `argument-hint`). Mutant: a copy of the hook with
  `drop_skill_keys` restored on both sides of the seven rows. It passes the 92 earlier cases and
  fails exactly the four new ones. The real hook passes all 96.
- 2026-12-30, Stage 2 — `/minnel:accept` found Appendix J's new sentence telling a reader to
  rename the folder to keep the built-in `/plan`. In a project skill the `name` line sets the
  command, so the sentence now names both. Corrected before the commit.
- 2026-12-30, Stage 2 — one acceptance criterion is met only in part. `git grep
  '\.claude/commands/'` also finds the rituals paragraph of §10, which defines a command file
  and which Stage 3 rewrites; the criterion should have named it. Its other hits are the ones
  listed, plus ADR 0004 and a reviewer's note on this repository's own dropped copies.
- 2026-12-30, Stage 2 — also changed: Appendix R's intro no longer speaks of "the skill
  version", and a reviewer's note that named `drop_skill_keys` says the rule is gone.
- 2026-12-30, Stage 2 — checks on this commit's tree, macOS:
  `.claude/hooks/tests/docs-consistency.sh` passes 96 cases; each of the seven appendix blocks
  equals its `plugin/skills/<name>/SKILL.md` by `diff`; `uv run zensical build --strict` finds
  no issues; `.claude/hooks/docs-consistency.sh --changed origin/main` reads 38 files with no
  finding, and the hook, its tests and `mkdocs.yml` are covered by no check. Nothing under
  `plugin/` changed since the branch's base. The Definition of Done walk passes, review pending.
- 2026-12-30, Stage 3 — ran on Fable 5.2, as suggested.
- 2026-12-30, Stage 3 — §10 against its Stage 1 text, sentence by sentence: 17 sentences are
  replaced by 20 and the other 35 are unchanged, the table's seven rows and the chart among
  them. The who-drives rules keep their words; only the paragraph's opening changed. New: the
  short paragraph on command files, with the two sentences for adopters. "A skill is not a
  subagent" gains "Unless it sets `context: fork`", so it agrees with the skills paragraph
  above it, which says a skill can run in a subagent.
- 2026-12-30, Stage 3 — also reworded in the guide: "review commands" of other plugins and
  "`/minnel:` commands" are skills (Anthropic's engineering plugin ships a `skills/` folder and
  no `commands/`, read through gh's 24-hour cache), and the set-up step names §10 as "skills
  and rituals (§10)" without the word "section" twice.
- 2026-12-30, Stage 3 — every "built-in" left, against Claude Code's docs read today. `/plan`
  (the guide, Appendix J, one reviewer note): the commands reference lists it with no Skill
  mark. The Explore and Plan subagents (the methodology, the field notes): the sub-agents docs
  head them "Built-in subagents". `builtin` in `command-segments.awk` and its appendix copy is
  the shell word. Two released changelog entries keep "built-in `/code-review`", and the
  Unreleased entry quotes the old word. `/security-review` has no Skill mark either; nothing
  here calls it built-in.
- 2026-12-30, Stage 3 — every "command" left in the published docs (the two READMEs,
  `docs/index.md`, the methodology, the field notes, the guide and the appendices), 137 uses.
  Older format, correct as written: the methodology's paragraph on command files (two), the
  retro's list of what it prunes (the methodology once, Appendix L four times). Dated records in
  the field notes: six, among them "a slash command" and a test plugin's commands on 2.1.181. A
  docs address: `ship-command`. The rest are shell commands, such as the check command and an
  update command, or the `command` key of a hook's configuration.
- 2026-12-30, Stage 3 — the two changed plugin files' summaries, read against the new text: the
  agent's `description` is one of the four sentences; the skill's `description` names no
  `/code-review`; the guide's paragraph and the changelog entry say "bundled skill". No skill
  step that branches changed.
- 2026-12-30, Stage 3 — checks on this commit's tree, macOS, Claude Code 2.1.358:
  `all-awks.sh` passes 814 cases under awk 20200816, mawk 1.3.4 20260302 and gawk 5.4.2;
  `claude plugin validate plugin` and `claude plugin validate .` pass with no warning;
  `.claude/hooks/tests/docs-consistency.sh` passes 96 cases; `uv run zensical build --strict`
  finds no issues; `.claude/hooks/docs-consistency.sh --changed origin/main` reads 42 files
  with no finding, and the hook, its tests and `mkdocs.yml` are covered by no check. Under
  `plugin/` the branch changes four lines in two files. The Definition of Done walk passes,
  review pending.
- 2026-12-30, Stage 4 — `/code-review high` on `d7f9753..7fff752` reported no important
  issues. It ran in the main conversation, so it has no duration or token count of its own.
- 2026-12-30 — review: thorough, d7f9753..7fff752, 611 s, 171,523 tokens, 7 Suggestions
  - Suggestion · .claude/hooks/tests/docs-consistency.sh · the new cases pin only the Appendix J row
  - Suggestion · docs/appendices/skills.md · "It" after `/code-review` can bind to the wrong skill
  - Suggestion · CHANGELOG.md · "each of those appendix copies" points back across another entry
  - Suggestion · CHANGELOG.md · "§10 says" uses the section number as a noun
  - Suggestion · docs/plugin.md · renaming a copy of `plan` must change its `name` line too
  - Suggestion · .claude/hooks/docs-consistency.sh · comment's "Appendices J to R" takes in O and Q
  - Suggestion · docs/appendices/skills.md · unquoted `${CLAUDE_SKILL_DIR}` path may not match
- 2026-12-30, Stage 4 — which copies ran: the installed plugin's `premerge` skill and
  `code-reviewer` agent, whose text still says "built-in". So the review was not a live run of
  the four reworded sentences. The branch's copies load with `claude --plugin-dir ./plugin`.
- 2026-12-30, Stage 4 — fixed after the review, each checked against its finding. The hook's
  tests pin each of the seven rows by its `name` line, and Appendix J's `argument-hint` too:
  108 cases. Two mutants passed the 96 earlier cases, and each now fails: the hook without its
  Appendix R row fails two, and the hook with `drop_skill_keys` back on the K to R rows fails
  twelve. Appendix R's intro names `/premerge`, both changelog entries are reworded, the
  hook's comment names the seven appendices, and Appendix L's intro is reflowed with no word
  changed. Left: the guide's sentence on a copy of `plan`, which the earlier branch wrote and
  this one doesn't touch, and the unquoted path, which is in the ritual's text.
- 2026-12-30, Stage 4 — the site, built from `7fff752` and opened in a browser:
  `appendices/skills-and-commands/#appendix-l-retro-skill` lands on Appendix L's heading in
  `appendices/skills/`; the appendix index's `skills.md` link opens that page, whose eight
  headings and path lines show skills; `methodology/#10-skills-and-rituals` lands on the
  heading. The guide, the README and the appendix index link to the methodology and the
  appendix index only, and each resolves. No page links to an appendix heading.
- 2026-12-30, Stage 4 — checks on this commit's tree, macOS:
  `.claude/hooks/tests/docs-consistency.sh` passes 108 cases; `uv run zensical build --strict`
  finds no issues; `.claude/hooks/docs-consistency.sh --changed origin/main` reads 43 files
  with no finding, and the hook, its tests and `mkdocs.yml` are covered by no check. Nothing
  under `plugin/` changed since `7fff752`, so its `all-awks.sh` and validation records stand.

## Decisions
- 2026-12-30 — §10 is titled "Skills and rituals" and the appendix file is
  `docs/appendices/skills.md`, on the maintainer's choice — the section has two halves, and the
  file's siblings are each named for one artefact type.
- 2026-12-30 — each appendix copy of a ritual equals the plugin's `SKILL.md`, on the maintainer's
  choice — one fewer intended difference for the consistency hook to ignore.
- 2026-12-30 — the "built-in" wording for `/code-review` is in scope, on the maintainer's word
  at the plan's review — so two files under `plugin/` change, by four sentences.

## Corrections
- 2026-12-30 — the first plan left the "built-in" wording for `/code-review` out of scope. The
  maintainer brought it in before approving.
- 2026-12-30 — three figures written from memory were wrong before their commits: the
  changelog's "Appendices I to R" for a file that holds I to N, P and R, "eleven places" for
  twelve, and "18 sentences replaced by 21" for 17 and 20. The acceptance check or a recount
  caught each.
- 2026-12-30 — a letter range took in appendices held elsewhere three times: that changelog
  line, the hook's comment ("Appendices J to R") and a reviewer's note. The review found the
  comment.
- 2026-12-30 — two facts about Claude Code were written before they were read: a docs anchor
  that didn't exist, and that renaming a copied skill's folder renames its command. Both were
  corrected before the commit, the second by the acceptance check.
- 2026-12-30 — the changelog used the skills section's number as a noun twice ("§10 is now
  titled", "§10 says"). The review found one.
- 2026-12-30 — Appendix R's "It takes an optional depth" came to follow a sentence ending in
  `/code-review`, once that sentence was reworded. The review found it.
- 2026-12-30 — the thorough review was estimated at $2 to $3, from a standard run, and cost
  about $4.19.
- 2026-12-30 — a plan line ran past 100 columns twice. Each was written through a script, where
  the edit hook doesn't run, and `--changed` caught it before the commit.
- 2026-12-30 — retro: 0 escaped of 0 fixes since d8a50c4; the branch had not merged, and its one
  fix, f4de2b5, repairs its own review's findings
- 2026-12-30 — the first retro's commits, a new hook check among them, were pushed to the pull
  request after its review, and it merged before the re-run that was due. The review ran on main
  and found a Warning: a list item's wrapped line starting "2026." gave a false finding.
- 2026-12-30 — the bare-number check's changelog entry and rule listed fewer files than the check
  reads. Both were written from the design, not from the hook. The review on main found it.
- 2026-12-30 — three reviews in a row found hook behaviours that no case pinned, each after the
  author's own mutants had passed: the drift rows, then three mutants of the bare-number check,
  then six. The last nine were changed patterns, which a deleted line can't make.
- 2026-12-30 — a thorough review was estimated at 10 to 13 minutes and $3 to $4, and took 21
  minutes and about $4.15. The one before it was estimated at 10 minutes and took 13.
- 2026-12-30 — `git rev-parse --short` was given two revisions twice and failed both times. The
  second stopped a push before it ran.
- 2026-12-31 — the release cut reworded a backlog line to "the first-run items", which named
  nothing. The light review found it.
- 2026-12-31 — retro: 2 escaped of 4 fixes since d8a50c4, up to b7ae7f1; 8462314 and bec05af
  repair 6e6983c, and bec05af also 21a5409
