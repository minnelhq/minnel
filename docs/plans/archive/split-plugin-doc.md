# Plan: split the plugin doc   (approved 2026-12-30)

**Status:** done (2026-12-30) — `docs/plugin.md` is a guide for using Minnel, with a settings
section and its test detail in the field notes. Its packaging advice is retired: the table of
what the plugin ships is in the appendix index, and the methodology links Anthropic's plugin
docs. The plan set out to make two pages and ended with one (see Decisions). Not merged yet.

## Context

`docs/plugin.md` has two audiences and doesn't say so. People using Minnel get the install,
removal and layout sections, about 4,400 of its 6,200 words. Engineers packaging their own setup
as a plugin get the opening essay and the last four sections. The README sends newcomers to this
page. They first read why packaging a setup is worth it, and the install section (about 3,200
words) mixes its commands with test results and review-trial figures. The nine settings a project
can change sit inside long bullets.

Agreed on 2026-12-30: split the page, then reorganise the user page. Name each file for what it
holds, even where that breaks links from older versions of Minnel's docs.

## Goal

A Minnel user finds how to install, set up, configure, update, fix and remove the plugin on one
page written for them. Rolling your own plugin has its own page, which leans on Anthropic's plugin
docs for the general mechanics. No tested claim is lost.

## Design

- **The user page** is `docs/plugin-guide.md`, titled "Plugin guide". `docs/plugin.md` moves there
  with `git mv`, so its history follows. A bare `guide.md` could be taken for the methodology,
  which is the guide to the way of working.
- **The other page** is `docs/roll-your-own-plugin.md`, titled "Roll your own plugin" and "Roll
  your own" in the site's navigation. It takes the opening essay, the shape of a plugin, what to
  package, the migration path and the sequencing.
- **Old addresses.** Nothing is kept for their sake, and headings are free to change. The site
  does get one redirect line for each old address (`plugin.md` and `packaging-as-a-plugin.md`, both
  to the guide), because it costs a line and a renamed page should have one.
- **Guide order:** Install, Set up a project, What runs once installed, Settings, Update, When the
  wrong version loads, Let Claude start a ritual, A project with its own layout, Remove Minnel,
  How much use each piece has had.
- **What stays in the guide:** what a user does or sees, with one "tested on" line (version and
  date) where behaviour depends on Claude Code's version. How a claim was tested, and trial
  figures, move to `docs/field-notes.md`: a new Plugins section, and the review trials under
  Models beside "How long a review takes". The guide links to each note.
- **The roll-your-own page points outward for general mechanics:** Claude Code's plugin docs and
  plugin reference, and Anthropic's example plugin
  (`anthropics/claude-plugins-official`, `plugins/example-plugin`, seen 2026-12-30 through gh's
  24-hour cache). It keeps what those don't give: Minnel's own tree as a worked example, the
  mapping from the methodology to components, the pitfalls we tested, and the advice on what to
  leave out.

## Out of scope

- Rewording "Remove Minnel" and "A project with its own layout" beyond links. Both are recent and
  tested.
- Deciding whether the roll-your-own page earns its place, or rewriting its advice. It loses only
  what Anthropic's docs already say.
- Any change to the plugin's behaviour or the scaffold.
- The README beyond its links and "Read more" line.
- Released changelog entries and archived plans, which keep the old name.
- Cutting 0.28.0.

## Branch

One branch, `refactor/split-plugin-doc`, and one pull request. It starts from the commits that
closed the 0.28.0 plan, so they go in with it. Stage 1 can merge by itself if the split should be
out before 0.28.0 is cut.

The suggested models are judgements, not from measured runs. Stage 2 moves to Sonnet 5.6 if Stage
1's check proves easy to reuse. Stage 3 moves to Opus 5.6 if its inventory is agreed before it
starts.

---

## Stage 1 — split and rename   [done]

Suggested model: Sonnet 5.6. Text moves as written, and a script checks it.

- [x] Save `git show origin/main:docs/plugin.md` in the scratchpad as the baseline for every later
      check
- [x] `git mv docs/plugin.md docs/plugin-guide.md`, then move the five packaging sections and the
      opening essay to a new `docs/roll-your-own-plugin.md`. Each page gets its title, subtitle
      and a short opening that says what it covers and links to the other
- [x] Navigation and the two redirects — files: `mkdocs.yml`
- [x] Every reference to the old name, about 40 lines in 20 files. Links and link text:
      `README.md`, `docs/index.md`, `CONTRIBUTING.md`, `docs/methodology.md` (its packaging
      pointer goes to the new page), `docs/worked-example.md`, `docs/appendices/README.md`,
      `docs/appendices/hooks.md`, and the site addresses in `plugin/README.md`. Descriptions:
      the Layout line in `CLAUDE.md`
- [x] Rules and tooling that name the page: `.claude/rules/definition-of-done.md` ("ships only
      with the plugin" now means the roll-your-own page), `.claude/rules/guard-changes.md`,
      `.claude/rules/house-voice.md` (scope line gains the new page),
      `.claude/skills/add-section/SKILL.md`, a comment in `.claude/hooks/docs-consistency.sh`,
      and the nine reviewer notes under `.claude/agent-memory/minnel-code-reviewer/` that give
      the path
- [x] Comments in `plugin/scripts/doctor.sh` and `plugin/scripts/plan-recovery.sh` that name the
      file. ADR 0004 names it twice: add a dated amendment to its status line, and leave its body
- [x] Changelog, under Changed
- Acceptance:
  - Every line of the baseline is in exactly one of the two pages, apart from a listed few: the
    titles, subtitles, openings and the links between the pages.
  - `git grep` finds `plugin.md` and `minnel/plugin/` only in released changelog entries, archived
    plans, ADR 0004's body and the redirect lines.
  - `uv run zensical build --strict` is clean, and the built site has both pages and both
    redirects.
  - `.claude/hooks/docs-consistency.sh --changed origin/main` reports no finding.
  - `plugin/scripts/tests/all-awks.sh` and both plugin validations pass, since two scripts'
    comments and `plugin/README.md` changed. `mutate.sh --added` on both scripts shows only
    comment lines.

## Stage 2 — regroup the guide by task   [done]

Suggested model: Opus 5.6. The design is settled, but a paragraph is easy to drop.

- [x] Move whole paragraphs and bullets under the headings in Design. Reword only joins and the
      six "above" and "below" pointers, which become links to their sections
- [x] Update what names the old places: "under Install this plugin" in
      `.claude/rules/guard-changes.md` (three mentions), "intro, install steps" in the
      `add-section` skill, the "More" bullet in `plugin/README.md`, and each link that carried an
      old anchor
- Acceptance:
  - The Stage 1 line check passes against the regrouped guide, with each reworded join listed.
  - Each of the six pointers, and every link with an anchor into the guide, lands on the section
    that holds what it promises.
  - Strict build and `--changed` are clean.

## Stage 3 — settings table, field notes, trim   [done]

Suggested model: Fable 5.2. It judges what a user needs against what is evidence.

- [x] Before editing, list each paragraph and bullet of the regrouped guide in the plan's
      Deviations with where it goes: kept, shortened, moved to the field notes, or cut with a
      reason. Stop for the maintainer if anything is cut
- [x] Settings table: `MINNEL_BASH_GUARD`, the three `MINNEL_GIT_GUARD_*`, `MINNEL_CHECK_COMMAND`,
      `MINNEL_PLAN_RECOVERY`, `MINNEL_PLAN_POINTER`, `MINNEL_UPDATE_CHECK` and
      `MINNEL_LATEST_VERSION`, each with its values, default and effect, and where to set it. Take
      values and defaults from `plugin/scripts/*.sh`, not from the old prose.
      `MINNEL_EDITED_FILE` is listed apart: the check hook sets it for the command
- [x] Move test methods and figures to `docs/field-notes.md`: which install entry sets the
      version, two copies with one name, a ritual named in a message, and the review-depth trials.
      Leave a "tested on" line and a link
- [x] Shorten what is left, the scaffold step first (about 250 words in one paragraph)
- [x] Changelog entry updated — files: `docs/plugin-guide.md`, `docs/field-notes.md`,
      `CHANGELOG.md`
- Acceptance:
  - Every backticked term, Claude Code version and date in the baseline's user sections is in the
    guide or the field notes, or on the cut list. A script checks it.
  - Each setting in the table matches the script that reads it, name and default.
  - "Install" is under 500 words, and the first command is within 150 words of the page's top.
  - The built pages, seen in the browser pane at desktop width and 375 px: the settings and scope
    tables read without sideways scrolling at desktop width, and I report what 375 px shows.

## Stage 4 — the roll-your-own page points to Anthropic's docs   [done]

Suggested model: Opus 5.6. Each general claim is checked against the current docs.

- [x] Read the current plugin docs, the plugin reference and the example plugin's files. Record
      the addresses and the date in the plan
- [x] Open "The shape of a plugin" with those three links. Cut what they already give: the
      minimal manifest and the list of other component folders. Keep Minnel's tree, the mapping
      table, the agent caveat and "Curate, do not dump"
- [x] Check each of the four "silent failure" rules and each migration step against the docs.
      Keep a rule the docs don't state or that we tested ourselves, with its test line; link a
      rule the docs do state; correct or drop one the docs now contradict, and list it
- [x] Changelog entry updated — files: `docs/roll-your-own-plugin.md`, `CHANGELOG.md`
- Acceptance:
  - Each link opens the page it names, checked on the day.
  - Every general claim left on the page is listed in Deviations as "ours, tested" with its
    version and date, or "in the docs" with the address.
  - Strict build and `--changed` are clean.

## Stage 5 — retire the roll-your-own page   [done]

Suggested model: Opus 5.6, a judgement. The homes are agreed, but about fifteen files name the
page.

Added on 2026-12-30 (see Decisions). The page's own advice leaves the tracked docs, its public
facts get homes, and the page is deleted.

- [x] The mapping table and the "ships only with the plugin" paragraph go to
      `docs/appendices/README.md`, in place of its one paragraph on what the plugin ships
- [x] The two tested findings go to the field notes' Plugins section: a plugin can't ship
      rules, and a plugin's agents ignore frontmatter hooks
- [x] The methodology's packaging pointer names Anthropic's Create a plugin page and example
      plugin, and its trust paragraph stops naming the page. The guide's opening does the same
- [x] Delete `docs/roll-your-own-plugin.md` and its nav line. Fix what names it: `README.md`,
      `docs/index.md`, `CLAUDE.md`, the Definition of Done, the house-voice rule, the
      `add-section` skill, ADR 0004's amendment and four reviewer notes
- [x] Changelog entry updated
- Acceptance:
  - `git grep roll-your-own` finds only this plan, and the built site has no such page.
  - Every row of the page's table is in the appendix index, and each finding's version and
    date is in the field notes.
  - Every link the page gave to Anthropic's docs that survives returns 200 with its anchor.
  - Strict build and `--changed origin/main` are clean.

## Stage 6 — checks and review   [done]

Suggested model: the reviewer keeps the project's rules.

- [x] `plugin/scripts/tests/all-awks.sh`, both plugin validations, the strict site build and
      `--changed origin/main`, run on the final tree. Record each with its commit
- [x] `/minnel:premerge`. It proposes the depth; under `plugin/` only `plugin/README.md` changes,
      so I expect a standard review
- [x] From the built site, follow every link into the guide from `README.md`, `docs/index.md`,
      `plugin/README.md` and the methodology, and the old address
- Acceptance: every Definition of Done item holds, with no Critical finding outstanding. Pushing
  and the pull request wait for the maintainer.

---

## Challenge

- **Nobody has arrived, so why now?** The README sends every newcomer here, the work removes
  little, and the checks make it cheap to do safely.
- **The main risk is bending a tested claim.** Stages 1 and 2 move text without rewording it and a
  script checks them. Stages 3 and 4 rewrite, each from a list agreed or recorded first.
- **The order is a guess, as the scaffold's questions were.** It follows the tasks a user has, and
  reordering later costs little.
- **Pointing outward can rot.** Anthropic's pages and example plugin can move. The page dates the
  links, and the links replace text that went stale the same way.
- **The field notes grow** by roughly 800 words and gain plugin detail. They are already the home
  for dated, version-bound detail.
- **Left open:** whether the roll-your-own page is worth keeping.

## Verification

Stage by stage as above. End to end before the review: build the site with `--strict`, open both
pages and the field notes in the browser pane, and run the Stage 3 script against the baseline.

---

## Deviations
- 2026-12-30, Stage 1 — ran on Fable 5.2, the session's model, not the suggested Sonnet 5.6.
- 2026-12-30, Stage 1 — the line check: each of the baseline's 209 lines of text is in the two
  pages as often as before, apart from three. Its title and subtitle are replaced. Its versioning
  note is now two: the roll-your-own page keeps the note without the sentence on the one-step
  install, and the guide has a note of its own that holds that sentence. The pages have eight new
  lines: a title, a subtitle and an opening each, and the two notes.
- 2026-12-30, Stage 1 — the old name is left in more places than the acceptance line lists, each
  on purpose: the Unreleased changelog entry that says the page was split, ADR 0004's amendment,
  the reviewer's note on the redirects, and this plan.
- 2026-12-30, Stage 1 — the references came to 44 in 26 files. The methodology's two pointers to
  packaging go to the roll-your-own page, and its other three go to the guide. The reviewer's
  notes that say "the plugin doc" without a path stay as written.
- 2026-12-30, Stage 1 — the Unreleased changelog entries that said "the plugin doc" now say "the
  plugin guide". `docs/methodology.md` and `docs/worked-example.md` take today's date for a
  changed link.
- 2026-12-30, Stage 1 — checks, each run on this commit's tree, on macOS with Claude Code 2.1.358:
  - `plugin/scripts/tests/all-awks.sh`: 814 cases ok under each of awk 20200816, mawk 1.3.4
    20260302 and gawk 5.4.2.
  - `claude plugin validate plugin` and `claude plugin validate .`: both passed.
  - `.claude/hooks/tests/docs-consistency.sh`: 92 cases ok, for the hook's changed comment.
  - `uv run zensical build --strict`: no issues. The built site has `plugin-guide/` and
    `roll-your-own-plugin/`, and `plugin/` and `packaging-as-a-plugin/` each redirect to the
    guide. The guide's three linked anchors are in its page.
  - `.claude/hooks/docs-consistency.sh --changed origin/main`: 33 files read, no finding. No
    check covers `mkdocs.yml` or the hook itself.
  - `mutate.sh --added origin/main` on `scripts/doctor.sh` and `scripts/plan-recovery.sh`: no
    line to delete in either, since only comments changed.
- 2026-12-30, Stage 2 — ran on Fable 5.2, the session's model, not the suggested Opus 5.6.
- 2026-12-30, Stage 2 — the guide has nine sections, not the ten in Design. "Settings" waits for
  Stage 3, which writes its table: the settings sit inside the bullets under "What runs once
  installed", and this stage moves bullets whole.
- 2026-12-30, Stage 2 — the line check passes with seven lines reworded:
  - the heading "Install this plugin" is "Install";
  - two joins: "Then, in each project that adopts it:" is "In each project that adopts Minnel:",
    and "What else is active once installed:" is "Once Minnel is installed, these are active:";
  - the update paragraph, whose three "(below)" pointers link to "What runs once installed" (the
    update notice) and twice to "When the wrong version loads" (which install loads, and the
    synced copy);
  - set-up steps 4 and 5, whose "(below)" link to "What runs once installed" (the reviewer and
    the doctor);
  - in "Remove Minnel", "above" links to "What runs once installed", where the guards' settings
    are. Stage 3 points it at the settings table.
- 2026-12-30, Stage 2 — links with an anchor into the guide, each checked against the section it
  lands on: `#remove-minnel` from `README.md`, `docs/index.md` and `plugin/README.md`;
  `#a-project-with-its-own-layout` from the methodology and Appendix C;
  `#when-the-wrong-version-loads` from `CONTRIBUTING.md`, the worked example and
  `plugin/README.md`, each on which copy runs. The README's and the site home page's "Install
  this plugin" links, which promised older versions, scopes and updates, now link the guide as a
  whole, as does the "More" bullet in `plugin/README.md`.
- 2026-12-30, Stage 2 — `.claude/rules/guard-changes.md` named the heading twice, not three
  times. Two of the reviewer's notes named it too and now name the new sections.
- 2026-12-30, Stage 2 — "Install" is 336 words after the regroup, so Stage 3's limit of 500 is
  already met.
- 2026-12-30, Stage 2 — checks, each run on this commit's tree, on macOS with Claude Code 2.1.358:
  - `plugin/scripts/tests/all-awks.sh`: 814 cases ok under each of awk 20200816, mawk 1.3.4
    20260302 and gawk 5.4.2.
  - `claude plugin validate plugin` and `claude plugin validate .`: both passed.
  - `uv run zensical build --strict`: no issues. The guide's page has an id for each of its nine
    headings.
  - `.claude/hooks/docs-consistency.sh --changed origin/main`: 34 files read, no finding. No
    check covers `mkdocs.yml` or the hook itself.
- 2026-12-30, Stage 3 — ran on Fable 5.2, as suggested.
- 2026-12-30, Stage 3 — the inventory, written before any edit. Nothing is cut.
  - Opening: kept. The versioning note's sentence on the one-step install moves beside the
    install commands it is about, so the first command comes sooner.
  - Install: every paragraph kept. The last one, seven sentences on unrelated points, becomes a
    sentence on the guards, a short list and its "tested on" line.
  - Set up a project: step 1, the scaffold, keeps every fact as a sentence and five labelled
    items: what it writes, what it asks, the settings and git hook, the architecture document,
    the working agreement. Steps 2 to 5 are kept.
  - What runs once installed: the eight bullets become subsections, so each has a heading and
    an address. The reviewer's two trial sentences move to the field notes. The guards' setting
    names, values and defaults move to "Settings", with the three notes on how settings behave.
    The check hook's bullet is split into short paragraphs, with its example as a code block.
    The doctor's reports become a list. The test-directory guard, the memory sweep, the update
    notice and the `jq` paragraph keep their words.
  - Settings: new. The nine settings, taken from the scripts, an example, and the notes moved
    from the guards.
  - Update: the one paragraph of ten sentences becomes four short ones, every fact kept.
  - When the wrong version loads: the rule, the doctor's command and the advice are kept. The
    desktop app's worktree behaviour and the two-marketplaces case move to the field notes, with
    how each was tested. Each "tested on" line stays, with a link.
  - Let Claude start a ritual, A project with its own layout, Remove Minnel, How much use each
    piece has had: kept as written. Two pointers to the settings link to the new section.
- 2026-12-30, Stage 3 — the plan named a field note for a ritual named in a message. That
  paragraph holds no method or figure beyond its "tested on" line, so it stays whole in the
  guide and gets no note.
- 2026-12-30, Stage 3 — the settings are two tables, not one. A four-column table of all nine
  broke every setting's name mid-word at 1024, 1280 and 1440 px. The guards' table (setting,
  default, what it covers) and the hooks' (setting, default, what it does) keep each name on one
  line at 1280 px, with the values in the sentence above the first and the detail in a list
  below the second.
- 2026-12-30, Stage 3 — the guide is restructured, not shorter. Nothing could be cut without the
  maintainer, so it went from 4,551 words to 4,753: "What runs once installed" fell from 1,507 to
  1,392, "Settings" adds 308, and the scaffold step's one paragraph is a sentence and five
  labelled items of about the same length. The field notes grew from 2,633 words to 3,108.
- 2026-12-30, Stage 3 — acceptance, on this commit's tree, macOS, Claude Code 2.1.358:
  - Terms: a script finds all 196 backticked terms, versions and dates of the baseline's user
    sections in the guide or the field notes. A second pass listed the 38 baseline sentences no
    longer word for word, and each one's facts were found by reading.
  - Settings: the scripts name ten `MINNEL_` variables, the nine in the tables and
    `MINNEL_EDITED_FILE`. Defaults read from `bash-guard.sh` (block), `git-guard.sh` (block,
    allow, ask; any other value is block), `plan-recovery.sh` and `update-check.sh` (on, `off`),
    `check-hook.sh` and `doctor.sh` (unset).
  - "Install" is 364 words, and the first command comes 142 words into the page.
  - Browser pane, the site served by `zensical serve`. At 1280 px no table on the guide or the
    field notes scrolls sideways and no code in a table wraps. At 375 px the guide's tables fit
    the width with every setting name and path broken across two lines; the field notes' trial
    table, four columns, scrolls sideways, as its five-column neighbour does.
  - `uv run zensical build --strict` finds no issues, and all 41 links with an anchor into the
    guide, the field notes or the worked example land on an id in the built pages.
    `.claude/hooks/docs-consistency.sh --changed origin/main` reads 35 files with no finding;
    `mkdocs.yml` and the hook itself are covered by no check. Nothing under `plugin/` changed,
    so `all-awks.sh` and the validations were not run again.
- 2026-12-30, Stage 3 — `/minnel:accept` walked the Definition of Done: every item passes, with
  the review pending until the branch is ready to merge.
- 2026-12-30, Stage 4 — ran on Fable 5.2, the session's model, not the suggested Opus 5.6.
- 2026-12-30, Stage 4 — what was read, all under `https://code.claude.com/docs/en/`:
  `plugins/overview`, `plugins/create`, `plugins/components`, `plugins/manifest-reference`,
  `plugins/publish`, `plugins/create-marketplace`, `plugins/install`, `plugins/loading`,
  `plugins/cli-reference`, `plugins/security`, `plugins/troubleshooting`, `skills`, `sub-agents`
  and `hooks`. The docs were reorganised since the page's last check: the old `plugins` and
  `plugins-reference` addresses redirect to `plugins/overview` and `plugins/manifest-reference`.
  The example plugin's file list and README, and `plugin-dev`'s README, came from
  `anthropics/claude-plugins-official` through gh's 24-hour cache.
- 2026-12-30, Stage 4 — the docs contradict nothing on the page. Cut, as the docs give it: the
  list of other component folders, the minimal manifest (the docs now call the manifest
  optional, with `name` its only required key), the list of agent fields a plugin supports,
  the note that a converted command needs a `name` (the folder names the skill), and migration
  steps 1 to 3, which the docs' own walk-through covers.
- 2026-12-30, Stage 4 — each general claim left on the page.
  - In the docs: a plugin is one directory of components installed as a unit
    (`plugins/overview`); components are found by their default folder
    (`plugins/manifest-reference#standard-layout`); only `plugin.json` goes inside
    `.claude-plugin/` (`plugins/create#plugin-layout`); `${CLAUDE_PLUGIN_ROOT}` and its quoting
    (`plugins/manifest-reference#environment-variables`); `commands/` is the older format
    (`plugins/components#commands`); `disable-model-invocation`
    (`skills#control-who-invokes-a-skill`); skills and agents take the plugin's name as a prefix
    (`plugins/components#skills`, `#agents`); a `CLAUDE.md` at the plugin root isn't loaded
    (`plugins/components#skills`); `hooks/hooks.json` has the shape of a settings file's hooks
    (`plugins/components#hooks`); the four agent fields a plugin ignores
    (`plugins/components#frontmatter-fields-in-plugin-agents`); `agent_type` in a hook's input,
    with the plugin's prefix (`hooks#common-input-fields`, `hooks#subagentstart`); the
    conversion steps, and a hook left in both places running twice
    (`plugins/create#convert-an-existing-claude-setup`); positional arguments counted from zero
    (`skills`); `claude plugin validate` and `plugin details` with `--plugin-dir`
    (`plugins/cli-reference#plugin-details`); the marketplace file and the install command
    (`plugins/publish#publish-through-your-own-marketplace`).
  - Ours, tested: rules don't load from a plugin (Claude Code 2.1.181, 2026-06-19). The docs'
    standard layout lists no rules folder, which agrees without saying so. On 2.1.358, for a
    scratch plugin holding `rules/` and `.claude/rules/`, `claude plugin validate` passed with
    no word on either and `plugin details` listed skills, agents, hooks, MCP servers and LSP
    servers. A headless run meant to repeat the 2.1.181 test showed nothing: the control, a
    rule in the scratch project itself, didn't reach the session either. The page cites only
    what `plugin details` listed.
  - Ours, in use here: a marketplace entry whose source is a subdirectory, `./plugin`, and
    `tests-dir-guard.sh` acting on `minnel:test-writer`, which `guards.sh` has cases for.
  - Ours, advice: the opening essay, turning commands into skills, "Curate, do not dump" and
    the sequencing.
- 2026-12-30, Stage 4 — checks on this commit's tree: all 14 external links on the page return
  200 with the title of the page they name, and each of the ten with an anchor finds its id.
  `uv run zensical build --strict` finds no issues, and `--changed origin/main` reads 35 files
  with no finding. Nothing under `plugin/` changed.
- 2026-12-30, Stage 4 — `/minnel:accept` walked the Definition of Done: every item passes, with
  the review pending until the branch is ready to merge.
- 2026-12-30, Stage 5 — ran on Fable 5.2, the session's model, not the suggested Opus 5.6.
- 2026-12-30, Stage 5 — where each part of the page went. The table's 14 rows and the "ships
  only with the plugin" paragraph are in `docs/appendices/README.md` under "What the plugin
  ships", with two notes now linking the field notes. The two findings are field notes, "A
  plugin cannot ship rules" and "Plugin agents ignore frontmatter hooks". The methodology's
  packaging pointer links Anthropic's Create a plugin page, its conversion walk-through and
  the example plugin. The plugin's tree is dropped: `plugin/` shows it, and it was one more
  list to keep in step. The page's own advice (the essay, what to leave out, the migration
  notes, the sequencing) is out of the tracked docs. Stage 4's links to `plugin-dev` and to
  five other docs anchors went with the page.
- 2026-12-30, Stage 5 — acceptance, on this commit's tree. `git grep` finds the page's name
  only in this plan, and the built site has no such page. A script finds all 14 rows in the
  appendix index, and the findings' versions and dates in the field notes. The eight links to
  Anthropic's docs and example plugin left in the methodology, the guide and the field notes
  return 200, and the four with an anchor find its id. `uv run zensical build --strict` finds
  no issues, with an id for each of the three new headings. `--changed origin/main` reads 34
  files with no finding; `mkdocs.yml` and the hook itself are covered by no check. Nothing
  under `plugin/` changed.
- 2026-12-30, Stage 5 — `/minnel:accept` walked the Definition of Done: every item passes, with
  the review pending until the branch is ready to merge.
- 2026-12-30, before Stage 6 — the guide's file is `docs/plugin.md` again (see Decisions). The
  earlier records above name it as it was then. 38 references in 21 files point at the old
  name once more, and the site links in `plugin/README.md` are `…/minnel/plugin/…`, the
  published address. `mkdocs.yml` keeps main's one redirect, `packaging-as-a-plugin.md` to
  `plugin.md`; the address this branch had used was never published, so it gets none. Four
  files are back to main's text: `plugin/scripts/doctor.sh`, `plugin/scripts/plan-recovery.sh`,
  the consistency hook, where only a comment naming the file had changed, and one reviewer
  note on the redirects. Under `plugin/`, the branch now changes `plugin/README.md` alone.
- 2026-12-30, before Stage 6 — checks on this commit's tree, macOS, Claude Code 2.1.358:
  `all-awks.sh` passes 814 cases under awk 20200816, mawk 1.3.4 20260302 and gawk 5.4.2;
  `claude plugin validate plugin` and `claude plugin validate .` pass; `uv run zensical build
  --strict` finds no issues, with the guide at `plugin/` and the old address redirecting to
  it; all 47 links to the guide, the field notes, the worked example, the appendix index and
  the methodology that name an anchor or the file land where they point;
  `.claude/hooks/docs-consistency.sh --changed origin/main` reads 27 files with no finding,
  and `mkdocs.yml` is covered by no check. The Definition of Done walk passes, review pending.
- 2026-12-30 — review: standard, 27d9221..db13fcc, 238 s, 120,404 tokens, about $2.28 on
  Fable 5.2, 2 Warnings, 5 Suggestions
  - Warning · docs/backlog.md · the Now line described the two-page design the branch dropped
  - Warning · docs/design/0004-ship-the-plugin-from-this-repo.md · a consequence cites advice
    the amendment didn't cover
  - Suggestion · docs/field-notes.md · the 2.1.358 sentence read as a repeat of the rules test
  - Suggestion · docs/field-notes.md · the opening named one section where two serve the guide
  - Suggestion · docs/plans/archive/release-0.28.0.md · a cut stage was marked done
  - Suggestion · docs/plans/split-plugin-doc.md · Stage 6's steps unticked
  - Suggestion · plugin/README.md · installed copies link an anchor the guide no longer has
- 2026-12-30, Stage 6 — fixes, each checked against its finding. The backlog's Now line takes
  the wording the review gave. ADR 0004's amendment covers the sequencing advice and sits last,
  in date order. The field note says what `plugin details` listed, and the notes' opening names
  the Plugins section and the review-trial note; the line under the Plugins heading stays, as
  each sibling section has one. The archived plan's cut stage is marked `[cut]`. The last
  Suggestion stands: an installed copy up to 0.27.0 opens the guide at its top, which the plan
  chose. No re-run is due: neither Warning's fix touches code or a published doc.
- 2026-12-30, Stage 6 — the link walk, in the browser pane on the built site. Each of the 12
  links into the guide from `README.md`, `docs/index.md`, `plugin/README.md` and the
  methodology opens the guide, and the six with an anchor land on the heading they name. The
  methodology's two new links land on "A plugin cannot ship rules" and "What the plugin ships".
  The old address, `packaging-as-a-plugin/`, redirects to the guide and keeps its anchor.
- 2026-12-30, Stage 6 — the appendix index's table, seen at 1280 px: three columns, no sideways
  scrolling, with eleven code spans broken across two lines, as the table had on its old page.
  At 375 px it fits the width without scrolling.
- 2026-12-30, Stage 6 — checks on this commit's tree: `uv run zensical build --strict` finds
  no issues, and `--changed origin/main` reads 27 files with no finding. Nothing under
  `plugin/` changed after db13fcc, so its `all-awks.sh` and validation records stand.

## Decisions
- 2026-12-30 — name each file for what it holds, `docs/plugin-guide.md` and
  `docs/roll-your-own-plugin.md` — because the maintainer is the only user so far, and a link
  from an older version of the docs matters less than a name that says what the page is.
- 2026-12-30 — retire `docs/roll-your-own-plugin.md` — because the maintainer judged that it
  read as an internal document with one reader. Anthropic's docs now cover the general
  mechanics, which Stage 4 had already cut down to links. What adopters and this repository's
  rules rely on moves to the appendix index and the field notes.
- 2026-12-30 — the guide's file goes back to `docs/plugin.md`, on the maintainer's word — with
  the roll-your-own page retired there is one plugin page again, so the name no longer has to
  tell two pages apart. Its title stays "Plugin guide".
