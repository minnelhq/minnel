# Plan: split the plugin doc   (approved 2026-12-30)

**Status:** in progress — Stage 3 of 5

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

## Stage 3 — settings table, field notes, trim   [current]

Suggested model: Fable 5.2. It judges what a user needs against what is evidence.

- [ ] Before editing, list each paragraph and bullet of the regrouped guide in the plan's
      Deviations with where it goes: kept, shortened, moved to the field notes, or cut with a
      reason. Stop for the maintainer if anything is cut
- [ ] Settings table: `MINNEL_BASH_GUARD`, the three `MINNEL_GIT_GUARD_*`, `MINNEL_CHECK_COMMAND`,
      `MINNEL_PLAN_RECOVERY`, `MINNEL_PLAN_POINTER`, `MINNEL_UPDATE_CHECK` and
      `MINNEL_LATEST_VERSION`, each with its values, default and effect, and where to set it. Take
      values and defaults from `plugin/scripts/*.sh`, not from the old prose.
      `MINNEL_EDITED_FILE` is listed apart: the check hook sets it for the command
- [ ] Move test methods and figures to `docs/field-notes.md`: which install entry sets the
      version, two copies with one name, a ritual named in a message, and the review-depth trials.
      Leave a "tested on" line and a link
- [ ] Shorten what is left, the scaffold step first (about 250 words in one paragraph)
- [ ] Changelog entry updated — files: `docs/plugin-guide.md`, `docs/field-notes.md`,
      `CHANGELOG.md`
- Acceptance:
  - Every backticked term, Claude Code version and date in the baseline's user sections is in the
    guide or the field notes, or on the cut list. A script checks it.
  - Each setting in the table matches the script that reads it, name and default.
  - "Install" is under 500 words, and the first command is within 150 words of the page's top.
  - The built pages, seen in the browser pane at desktop width and 375 px: the settings and scope
    tables read without sideways scrolling at desktop width, and I report what 375 px shows.

## Stage 4 — the roll-your-own page points to Anthropic's docs   [not started]

Suggested model: Opus 5.6. Each general claim is checked against the current docs.

- [ ] Read the current plugin docs, the plugin reference and the example plugin's files. Record
      the addresses and the date in the plan
- [ ] Open "The shape of a plugin" with those three links. Cut what they already give: the
      minimal manifest and the list of other component folders. Keep Minnel's tree, the mapping
      table, the agent caveat and "Curate, do not dump"
- [ ] Check each of the four "silent failure" rules and each migration step against the docs.
      Keep a rule the docs don't state or that we tested ourselves, with its test line; link a
      rule the docs do state; correct or drop one the docs now contradict, and list it
- [ ] Changelog entry updated — files: `docs/roll-your-own-plugin.md`, `CHANGELOG.md`
- Acceptance:
  - Each link opens the page it names, checked on the day.
  - Every general claim left on the page is listed in Deviations as "ours, tested" with its
    version and date, or "in the docs" with the address.
  - Strict build and `--changed` are clean.

## Stage 5 — checks and review   [not started]

Suggested model: the reviewer keeps the project's rules.

- [ ] `plugin/scripts/tests/all-awks.sh`, both plugin validations, the strict site build and
      `--changed origin/main`, run on the final tree. Record each with its commit
- [ ] `/minnel:premerge`. It proposes the depth; two scripts change in comments only, so I expect
      a standard review
- [ ] From the built site, follow every link into either page from `README.md`, `docs/index.md`,
      `plugin/README.md` and the methodology, and both old addresses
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

## Decisions
- 2026-12-30 — name each file for what it holds, `docs/plugin-guide.md` and
  `docs/roll-your-own-plugin.md` — because the maintainer is the only user so far, and a link
  from an older version of the docs matters less than a name that says what the page is.
