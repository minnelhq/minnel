# Methodology appendices — skills

Drop-in skill definitions for the methodology — the example skill, the six rituals and the review skill. Companion to `../methodology.md`; the full index is in this directory's `README.md`.

## Appendix I — example skill

`.claude/skills/add-importer/SKILL.md`

```markdown
---
name: add-importer
description: Scaffold a new data-source importer following project conventions. Use when adding support for a new external source — a new file format, API, or feed.
allowed-tools: Read, Glob, Grep, Edit, Write, Bash
---

# Add a data-source importer

When asked to add an importer for a new source:

1. Read an existing importer as the template — match its structure rather than
   inventing a new one.
2. Confirm the source format against a real sample before writing any parsing
   code — never guess field order, encoding, or date locale.
3. Implement the parser against the shared importer interface; do not bypass it.
4. Route every record through the project's normal write and validation path;
   never write to the store directly (see the Invariants in CLAUDE.md).
5. Add tests: happy path, empty input, malformed record.
6. Run the suite and report results.

Out of scope: changing the importer interface itself — raise that as a separate
decision (ADR).
```

## Appendix J — `/plan` skill

The plugin ships the same file as `/minnel:plan` (`plugin/skills/plan/SKILL.md`). Claude Code has a built-in `/plan` of its own, and in a terminal session a project skill named `plan` replaces it ([skills docs](https://code.claude.com/docs/en/skills#resolve-skills-that-share-a-name)). To keep both, give the folder and the `name` line another name.

`.claude/skills/plan/SKILL.md`

```markdown
---
name: plan
description: Enter plan mode with the house rules — explore read-only, challenge the approach, then present a plan for approval.
argument-hint: "<task>"
disable-model-invocation: true
---

Enter plan mode for: $ARGUMENTS

Work read-only until I approve a plan. Do not edit files.

1. Explore, read-only. Read the active plan (in docs/plans/ by default) and the invariants in
   CLAUDE.md yourself, and for a structural task the architecture document CLAUDE.md points to,
   where there is one; delegate wider search to the Explore agent, restating any invariant it
   must respect (it skips CLAUDE.md).
2. Decide whether to plan. Skip the ceremony for trivial work: a one-line or single-file change
   with no invariant in play. Say so and stop. Otherwise (a refactor, an architectural choice,
   or anything touching an invariant) continue.
3. Draft the plan: goal, ordered stages, per-stage steps with acceptance criteria, and an
   explicit out-of-scope list.
4. Challenge it before presenting: argue why it might not be worth doing, and find the holes
   in the acceptance criteria. Fold what survives back in.
5. Present through the exit-plan tool. On approval, if the work is multi-stage or won't finish
   this session, write it to <name>.md in the plans folder (docs/plans/ by default; Appendix D)
   and update the active-plan pointer to name it.
```

## Appendix K — `/accept` skill

The plugin ships the same file as `/minnel:accept` (`plugin/skills/accept/SKILL.md`).

`.claude/skills/accept/SKILL.md`

```markdown
---
name: accept
description: Check the current diff against the Definition of Done and the active plan stage's acceptance criteria. Run it before reporting a plan stage or a non-trivial change done.
---

Check the current change against the Definition of Done. Do not declare it done until
every item is verified. This check only reports: fix what it finds as a separate step.

1. Run `git diff` (and `git status`) to see exactly what changed.
2. Walk the Definition of Done (`.claude/rules/definition-of-done.md` by default) item by
   item. For each, state the command you ran or the evidence, and PASS / FAIL — not a vibe.
   An item due only before merge, such as the review, is *pending* until the branch
   is ready to merge, not FAIL.
3. Confirm the current stage's acceptance criteria in the active plan (in docs/plans/ by
   default) are met.
4. If anything FAILS or cannot be verified, stop and report it plainly. Do not work
   around it or soften the wording; list exactly what remains.
5. Only when every item passes, or is pending until merge, report the change ready,
   and say whether the plan status (Appendix D) still needs advancing and a user-facing
   line still needs drafting into CHANGELOG Unreleased (Appendix H).
```

## Appendix L — `/retro` skill

The plugin ships the same file as `/minnel:retro` (`plugin/skills/retro/SKILL.md`). Its pruning step
runs the plugin's `scripts/config-audit.sh`, which lists each configuration and memory file's line
count, each memory note over 5 KB and every path they name that no longer exists. It writes nothing
and runs only when the retro asks, so it costs no context in other sessions. Given the folder of
Claude Code's auto memory ([field notes](../field-notes.md#where-auto-memory-lives)), which the
retro passes when Claude's context names one, it audits that folder's notes too when it holds a
`MEMORY.md`, and flags its `MEMORY.md` once what Claude Code measures of it passes the 200 lines or
25,000 characters that load at session start. The script follows the counting rules in the [field
notes](../field-notes.md#auto-memorys-limit-and-claude-codes-own-checks), which also say where it
can still differ. Without the plugin, copy `plugin/scripts/config-audit.sh` from this repository
into the skill's folder, `.claude/skills/retro/`, keep it executable, and replace
`${CLAUDE_PLUGIN_ROOT}/scripts/` with `${CLAUDE_SKILL_DIR}/` in both places below. Claude Code's
`/doctor prompt-audit` (v2.1.283 or later) audits `CLAUDE.md`, rules, skills, commands and subagents
without the retro, and from v2.1.354 the saved memories that read as instructions. The retro's sweep
adds agent memory, the rest of auto memory, entries that repeat one another and what the finished
plan made obsolete. It reads the project's skills, commands and subagents itself, since the script
doesn't list them. Only you can start the prompt audit: Claude Code refuses it to Claude, so the
retro can't call it. The [field notes](../field-notes.md#the-prompt-audit-beside-the-retros-sweep)
compare the two on one seeded project. The retro also reads the review findings that `/premerge`
(Appendix R) records in the plan, one line each under a run's `review:` line.

`.claude/skills/retro/SKILL.md`

```markdown
---
name: retro
description: Run a methodology retro — surface recurring friction, propose config changes and prunings.
allowed-tools: Bash(${CLAUDE_PLUGIN_ROOT}/scripts/config-audit.sh *)
disable-model-invocation: true
---

Review what we had to correct during this plan. Read the Corrections section of the
active plan, or of the plan just closed (`docs/plans/archive/` by default):
/wrap adds each session's there. Add any correction from this session that isn't listed
yet. For each correction that recurred, propose the single most durable fix and say
where it belongs:

- a CLAUDE.md invariant or convention,
- a `.claude/rules/` entry,
- a PreToolUse/PostToolUse hook,
- a new or amended subagent or skill.

Then read the plan's `undelegated:` lines. /wrap adds one for work a session did in the
main conversation though the description of a custom subagent (the project's, mine or a
plugin's) covers it. Where one kind of work has two or more, propose a CLAUDE.md line
that hands it to that subagent by name, and say that delegating costs more: in a trial
on Claude Code 2.1.354 a delegated run cost up to a fifth more, and on small work it
saved little context. Rewording the subagent's `description` isn't a fix: in that trial
it changed nothing, and the CLAUDE.md line had every run that asked for tests delegate,
and no other.

Then read the plan's review findings: the lines /premerge adds under each `review:` line
in Deviations, one for each finding. Where one kind of finding came up in two or more
runs, treat it as a correction that recurred and propose its most durable fix from the
list above. A check that catches it before the review is worth more than a reviewer's
note that catches it during one. Then read the reviewer's memory notes
(`.claude/agent-memory/` by default) beside the findings. Propose correcting a note that
a finding contradicts, merging notes that record one kind of finding, and deleting a note
that a fix you propose makes redundant. With no finding lines in the plan, say so in one
line and skip this.

Count the escaped defects: the `fix` commits, merges left out, that reached the main
branch since the plan's file was added (`git log --follow --diff-filter=A` on it), up to
the next plan's file if one has been added since, so each fix counts in one plan's
retro. The next plan's is the oldest commit in `git log -M --diff-filter=A --format=%h
<added>..<main> -- <plans folder>/`, where `<added>` is the commit that added this plan; any
plan counts, a release plan included. `-M` keeps rename detection on, so an archive move
doesn't read as an add. With no plan, count since the last release tag. A fix escaped
when the defect it repairs was already on the main branch before the fix's own branch
began. It was caught when its own branch introduced the defect, including older text
that branch made stale, as a fix from that branch's review does. Read the fix's body
first: where it says what it repairs (its branch's review, a named commit), that
decides. Otherwise find the commit with `git blame` at its parent, on the lines it
changes or, for a pure insertion, the lines around it, ignoring lines it touches only in
passing (the changelog, a "Last updated" line, a reflow). This needs merge commits:
where the main branch has none (squash or rebase merges), say so and report only the
`fix` commits and what each repairs. If the commit style has no `fix` type, say so and
skip the count.

Report "N escaped of M fixes since <ref>", adding "up to <ref>" when the next plan's
file ends the count, each escaped fix with the commit it repaired, beside the count
recorded in the Corrections of the plan archived before this one, if any. Then add the
count to the plan's Corrections yourself, as a dated `retro:` line in the report's
words, such as `- 2026-12-15 — retro: 2 escaped of 5 fixes since daf5b3f, up to
3ebf668`: it is a record, not a correction, so it needs no review first. Skip it when
the plan already has a `retro:` line with the same count and range. With no plan, report
the count and write no line.

Then prune. Run
`${CLAUDE_PLUGIN_ROOT}/scripts/config-audit.sh --start "${CLAUDE_PROJECT_DIR}"` with one
more argument, the folder your context names for Claude Code's auto memory in this
project. If your context names none, say so in one line and leave it out. Start from its
output: each file's line count, each memory note over 5 KB, an auto-memory `MEMORY.md`
past the 200 lines or 25,000 characters that load at session start, and the paths they
name that no longer exist. Read the files it lists (`CLAUDE.md`, `.claude/rules/`,
`.claude/agent-memory/`, the auto-memory folder and my `~/.claude/` rules, among others).
Read the project's skills, commands and subagents too (`.claude/skills/`,
`.claude/commands/`, `.claude/agents/`), which it doesn't list. List each entry that:

- the finished plan made obsolete;
- repeats another entry or a Definition of Done item;
- names a file, flag or version that no longer holds;
- contradicts an entry in another scope (no scope takes precedence, so one must go).

Propose a delete, a merge or a rewrite for each, a split by topic or a trim for each
memory note over 5 KB, and a trim of an auto-memory index past what loads. In an
active plan, also propose deleting each Corrections entry that a proposed fix settles,
`undelegated:` lines included; an archived plan keeps its entries as a record.

Output the count, then a short list of concrete changes only — no narrative. Apart
from this session's corrections and the `retro:` line, do not apply them; I will review
first.
```

## Appendix M — `/release` skill

The plugin ships the same file as `/minnel:release` (`plugin/skills/release/SKILL.md`).

A release closes with a tag, and a published release where the host has them. Tag the commit that put the release on the main branch once its checks have passed (CI, if you have it), and where the host publishes releases, publish one from the tag with the version's changelog section as its notes. Both change shared state, so one owner confirms them with the user (see sessions and git hygiene, §9). Run `/release <version>` again once the release is merged and it proposes both.

`.claude/skills/release/SKILL.md`

```markdown
---
name: release
description: Draft unreleased changelog entries from the completed plan and commits; once a release is merged, tag and publish it.
argument-hint: "[version]"
disable-model-invocation: true
---

Prepare a changelog update — draft only, do not edit files until I approve.

If the version given ($ARGUMENTS) already has its heading in the changelog on the
remote's main branch (after `git fetch`) but no tag for that version on the remote
(`git ls-remote --tags origin`), the release is cut but not closed: skip the steps below
and propose the closing steps at the end instead.

1. Read the active plan and the commits since the last release tag. Find the commit
   style and changelog format in the conventions in context: the project's `CLAUDE.md`
   or `.claude/rules/`, else `~/.claude/CLAUDE.md` or `~/.claude/rules/` (the template
   labels them `Commit style:` and `Changelog:`). Where none names one, use its default:
   Conventional Commits for commits, Keep a Changelog for the changelog.
2. Summarise only the user-facing changes, one concise line each. When you shorten an
   entry already under the unreleased section, keep its category and a clause for each
   `feat` and `fix` commit since the last tag that it covered. First read those commits'
   bodies and the plan's review findings: a choice they record about an entry, such as
   its category or a clause a review asked for, stands. Then read the doc each shortened
   entry describes and check the shorter clause still holds there: shortening tends to
   drop a qualifier or narrow a list.
3. Sort them into the changelog format's categories. For Keep a Changelog: Added,
   Changed, Deprecated, Removed, Fixed, Security. Omit empty categories. With
   Conventional Commits, a commit's type suggests its category (`feat` → Added,
   `fix` → Fixed).
4. Propose these under the unreleased section of the changelog (`## [Unreleased]`
   in Keep a Changelog).
5. If a version was given ($ARGUMENTS), also propose the format's version heading
   over those entries, and keep the unreleased heading, now empty, above it. For Keep
   a Changelog: `## [$ARGUMENTS] - YYYY-MM-DD`, with today's date, below an empty
   `## [Unreleased]`.
6. If a version was given, read the backlog (`docs/backlog.md` by default) and list any
   item still under that version's heading in Next (or tagged `target: <version>`, the older
   format) at the top of the draft: work meant for this release is still open. If the
   conventions in context name a private-notes path (the template labels it
   `Private/working notes:`) and `git check-ignore` confirms git ignores a file there,
   check any backlog kept in it the same way, and name its items in this chat only. For
   each item, propose deleting its line if the commits show the item has shipped;
   otherwise propose finishing it before the cut, or moving it under a later release's
   heading or Unscheduled (for a tagged item, changing or dropping its tag). Propose
   removing the version's heading once it is empty. If no version was given, suggest one
   from the changes.
   Under Conventional Commits a `feat` makes a minor release, a `fix` a patch, and
   a breaking change a major.

Exclude internal-only changes (refactors, test scaffolding, doc tweaks) unless an
installer would notice. I will curate before anything is committed.

When cutting a release, fold every intended change into the unreleased section and
review it first, then cut once. Don't cut the release commit and amend later additions
into it.

To close a release once its commit is on the main branch, find the commit that put it
there (for a pull request, the merge or squash commit it made) and check that CI passed
on it; on GitHub, `gh run list --commit <commit>`. If a run failed or is still going,
tell the user which, and don't tag until it passes. If none is listed, wait a moment and
list again, since a run can take time to appear after a merge; if there is still none,
check whether the project runs CI on the main branch, and tag only if it doesn't. Then
make an annotated tag on that commit and push it:
`git tag -a v<version> -m v<version> <commit>`, then `git push origin v<version>`. If
the tag already exists locally, push it rather than make it again. Use the tag format
the conventions name, if they name one. Where the host publishes releases, publish one
from the pushed tag with the version's changelog section as its notes. On GitHub a
single newline in release notes shows as a line break, so first join each entry onto one
line in the notes file. Then run
`gh release create v<version> --verify-tag --title v<version> --notes-file <file holding
that section>`.
Pushing the tag and publishing the release change shared state, so run both only with
my go-ahead.
```

## Appendix N — `/wrap` skill

The plugin ships the same file as `/minnel:wrap` (`plugin/skills/wrap/SKILL.md`).

`.claude/skills/wrap/SKILL.md`

```markdown
---
name: wrap
description: Close out the session — confirm durable records are current, close a finished plan, then name it and say what landed and what is left open.
disable-model-invocation: true
---

End-of-session wrap. Work in order; do not edit files until I confirm each write.

1. Durable records — check and update:
   - Active plan: advance the current stage, tick completed steps, note deviations.
   - Changelog: draft any user-facing changes in the format the conventions in context
     name (Keep a Changelog under [Unreleased] by default).
   - Decisions: log any made this session in the plan, or propose an ADR if significant.
   - Corrections: add anything I had to correct this session to the plan's Corrections
     section, one dated line each, without proposing a fix: /retro reads them across the
     plan's sessions. If the plan has no Corrections section, add one after its Decisions,
     as Appendix D's skeleton does. With no active plan, list them in your closing message
     instead.
   - Undelegated work: add anything this session did in the main conversation that the
     description of a custom subagent (the project's, mine or a plugin's) covers, such
     as tests written here with a test-writing subagent installed, to the same section:
     one dated `undelegated:` line each, naming the work and the subagent, such as
     `- 2026-12-22 — undelegated: wrote the importer's tests; test-writer`. Leave out
     work I asked you to do here. It is a record for /retro, not a correction. With no
     active plan, give the lines in your closing message instead.
   - Unfinished work: list each thing I asked for that isn't finished, and each step either
     of us said is still to do, leaving out what was done, dropped or overtaken. For each
     that no file or issue records yet, propose one line: in the active plan when it belongs
     to a stage still to finish, otherwise in the backlog (docs/backlog.md by default), in
     the format its header or existing lines use. With no backlog, ask me where it should
     go. An item held only in a plan that step 2 will close counts as unrecorded: propose it
     for the backlog. Propose nothing for a Definition of Done item that is pending until
     merge, or for the merge itself. If I decline a line, don't add it, and don't propose it
     again this session.
2. Plan close-out: if the active plan's last stage is finished and every Definition of
   Done item passes, or is pending until merge (such as the review), close the plan.
   - Set its Status line to `**Status:** done (YYYY-MM-DD) — <outcome>`: today's date and
     a one-line outcome, naming any stage that was cut or deviated.
   - Mark every stage `[done]`, giving a cut stage a deviation note that says so, and
     tick each completed step. Then confirm with
     `grep -nE '\[current\]|\[not started\]|^[[:space:]]*[-*] \[ \]' <plan>` that nothing
     is left but skipped steps. A skipped step stays unticked, with a deviation note.
   - Clear the active-plan pointer where CLAUDE.md says it lives (by default the
     backlog's Now section), so it names no plan.
   - Create archive/ in the plans folder (docs/plans/ by default) if it is missing, then
     move the file there with `git mv`, or, if the plan was never committed, with `mv` and
     then `git add` the new path. Either stages the move at once: offer to commit it next,
     with the plan's other closing edits, before anything else is staged.
3. Closing lines: once I have answered every write and commit offered above, or there was
   none to offer, end your message with these three lines, as a list. Anything else the
   steps above put in your closing message goes before them.
   - `Name:` a session name for the work this session did: a plain phrase of two to six
     words in sentence case, such as `Importer retry on timeout`. Make it specific enough to
     tell this session from others on the same plan, so name the outcome, not the plan or a
     stage number. If the session did several things, name the main one.
   - `Landed:` which artefacts this session touched and where things landed, with the path
     of the plan it worked on, if any (its archive path if step 2 moved it) — not a
     re-narration of the work.
   - `Left open:` every item of these four kinds, each in a few words, on the one line with
     semicolons between them. With nothing open, write `none`.
     - Unfinished work from step 1, with the file or issue that records it, such as
       `retry on timeout (docs/backlog.md)`, or with `not recorded` when nothing does, as
       when I declined the line. A plan closed in step 2 doesn't count as a record.
     - A live plan's remaining stages, as one item naming the current stage and the plan
       file.
     - Definition of Done items pending until merge, and the merge, as one item with the
       branch or pull request, such as `review and merge (feat/add-importer)`.
     - Changes this session made that are still uncommitted (check `git status`), whether I
       declined a commit or none was offered, as one item with their state, such as
       `plan archive move (staged, not committed)`.

Produce all of the above yourself from the session and git history. Do not rely on the
native /recap — it may be unavailable in this environment.
```

Put the date first in a session's name ("2026-06-18 Importer retry on timeout") if you want
archived sessions to sort by date. Name and archive only sessions worth finding again: for a
five-minute fix, skip it. Before you close the session, give an item that `Left open` marks "not
recorded" a home, and commit or discard any uncommitted changes.

## Appendix P — `/triage` skill

The plugin ships the same file as `/minnel:triage` (`plugin/skills/triage/SKILL.md`).

`.claude/skills/triage/SKILL.md`

```markdown
---
name: triage
description: Triage the backlog — check each item still applies, reorder Next, group it by release and show the roadmap.
disable-model-invocation: true
---

Triage the backlog (`docs/backlog.md` by default). Draft only: do not edit files until I
approve.

1. Read the backlog, the active plan, the changelog the conventions in context name
   (`CHANGELOG.md` by default) and the commits since the last release tag. The
   active-plan pointer names the plan; it lives where `CLAUDE.md` says, by default in
   the backlog's Now section. If the conventions, in the project's `CLAUDE.md` or
   `.claude/rules/` or in `~/.claude/`, name a private-notes path (the template labels
   it `Private/working notes:`), and `git check-ignore` confirms git ignores a file
   there, read any backlog kept in it too.
2. Check that each item still applies. Flag any that has shipped (its outcome is in the
   changelog or the commits), is out of date (what it names has moved on), or duplicates
   another; an item the active plan covers is in progress, not stale. Propose deleting a
   shipped item, with an Unreleased line for its user-facing outcome if the changelog
   lacks one; rewriting or parking a stale one; and merging duplicates.
3. Re-tag what has changed (type, value, effort, why now). Before keeping or writing a
   why now that states a figure (copies, lines, notes), recount it against the files and
   say what you counted. Propose an order for Next: value against effort, with an item
   that others depend on ahead of them.
4. Propose a grouping for Next under a heading for each release (`### <version>`): the
   items due in the next release or the one after, earliest release first, and the rest
   under `### Unscheduled`. Keep step 3's order within each group, and leave Later
   ungrouped. Suggest each release's version from its items' types: under Conventional
   Commits a `feat` makes a minor release, a `fix` a patch and a breaking change a major.
   A `debt` or `chore` item needs no release of its own unless an installer would notice
   it. Flag a heading that names a version already released. If items carry an inline
   `target: <version>` tag instead, propose moving each under its version's heading and
   dropping the tag.
5. Show the roadmap: the active plan under Now, or none; then Next as grouped, each
   version with its suggested bump and the item types behind it; then Later as one
   undated group. Once the draft is applied, the tracked backlog shows the same grouping
   without the private items.
6. Include private items in the roadmap in this chat only, and group them under the same
   headings where they are kept. The tracked backlog groups tracked items only, and
   names a private blocker in general terms.
7. Present the draft as changes to the backlog, one line of reason each, followed by the
   roadmap. I choose what to apply.
```

## Appendix R — `/premerge` skill

The plugin ships the same file as `/minnel:premerge` (`plugin/skills/premerge/SKILL.md`). It starts the Appendix A reviewer, so the re-run rules live here rather than in the agent's description. Claude may run it unasked: it changes no file except the record of the run in the active plan, and the working agreement asks for the review before every merge. That record is a dated `review:` line with one line under it for each finding, which the retro (Appendix L) reads. With no plan the lines go in the PR description, which the retro does not read. The name keeps clear of `/review`, which Claude Code uses as an alias of its bundled `/code-review` skill. `/premerge` takes an optional depth and range (`/premerge thorough`), which its `argument-hint` declares.

`.claude/skills/premerge/SKILL.md`

```markdown
---
name: premerge
description: Start Minnel's pre-merge review of the branch. Works out the range, proposes a depth, passes the recorded check results to the code-reviewer subagent, and reports its findings with duration and tokens. Run it before merging a branch, and to re-run the review after fixes.
argument-hint: "[light|standard|thorough] [range]"
---

Start the pre-merge review of this branch: the `code-reviewer` subagent, checking the branch
against the Definition of Done. It changes no file except the record of the run in the
active plan, and never edits a PR. Fix what the review finds as a separate step. Claude
Code's bundled `/code-review` skill is a separate tool, and a run of it is not this review.

1. **The range.** Find the main branch (`git symbolic-ref --short refs/remotes/origin/HEAD`,
   else `main`) and the merge base with `git merge-base`. A first review covers
   `<merge base>..HEAD`. A re-run covers only the commits since the last run,
   `<head it reviewed>..HEAD`, from the run's record (step 8), except a deeper re-run, which
   repeats the last run's range. Use a range the user named instead. Name any uncommitted
   change: the review covers commits, so commit it first or say it is left out.
2. **Whether to run it.** Skip the review on a branch the project's working agreement names
   as trivial, and say so. For a re-run, follow the re-run rules below; when they say no
   re-run is due, say why and stop.
3. **The depth.** Propose one, with its reason in one line, unless the user named one:
   - light (effort `low`) for prose, config, docs and a release cut;
   - standard (effort `medium`) for an ordinary code change;
   - thorough (effort `high`, and ask the subagent for a thorough review) when the change
     touches a hook, guard or script, security or data handling, or an invariant, or is
     large.

   When the change fits more than one, take the deepest. Tiers the project sets in its
   working agreement or Definition of Done win over these.
4. **The recorded checks.** Find the commands the Definition of Done names that the author
   already ran: in the active plan's Deviations, else the PR description
   (`gh pr view --json body`). Pass each record as written, with its result and the commit
   it ran on, so the reviewer can cite it rather than run the command again.
5. **Tell the user** the depth and a rough time, taken from earlier runs recorded in the plan,
   the PR description or this session. Say when it is a guess.
6. **The bug hunt, for a thorough review.** When the review is thorough, first run Claude
   Code's bundled skill `/code-review high` on the step 1 range, as a revision range
   (`/code-review high <base>..HEAD`), so it sees the local commits a PR target would miss.
   Never pass `--fix` or `--comment`. It hunts for bugs in the code, and the reviewer then
   judges its findings beside the Definition of Done. Wait for its findings before step 7:
   in a terminal it runs as a background subagent, and they arrive when it completes. Skip
   this step for a light or standard review, and where `/code-review` isn't available: the
   reviewer then does the hunt itself.
7. **Start `code-reviewer`** (`minnel:code-reviewer` when it comes from the plugin) at that
   effort. For a light review, pass `model: sonnet`: in a trial on prose and docs it found
   what a larger model found, for fewer tokens at a lower price. Where the project's working
   agreement names a model for the reviewer, pass that one instead, at every depth. Brief it
   with the range, the depth, the records and any `/code-review` findings as written, and
   nothing else: it reads the diff and the Definition of Done itself.
8. **Report** its findings as it grouped them (Critical, Warning, Suggestion), with each
   `/code-review` finding once, as the reviewer rated it, then the durations and tokens of
   both runs as their results give them. Give the reviewer's closing line on its memory
   notes too, and say that any it changed are still to be committed on this branch. In the
   desktop app, `/code-review` also lists its own findings at its own severities: say that
   the ratings in the report are the reviewer's. Record the run in the active plan's
   Deviations as a dated `review:` line (depth, range, duration, tokens, outcome), so a
   re-run can start from its head, such as
   `- 2026-12-23 — review: light, a7cbbe0..6f95930, 21 s, 37,842 tokens, 1 Warning`. Under
   it add one line for each finding: its severity, its file where it has one, and what it
   found, in a dozen words or fewer, such as
   `  - Warning · docs/guide.md · an inserted sentence rebinds "it" in the next one`.
   A re-run adds lines only for findings no earlier run on the branch recorded. /retro
   reads these lines for kinds of finding that recur. With no active plan, give the user
   the record and its lines to add to the PR description.

Re-run rules:
- A fix for a Critical finding always gets a re-run.
- Otherwise re-run at most once on a branch: after a Warning fix that changes code or
  published docs, or after commits that aren't fixes for its findings or the reviewer's
  memory. Skip it when the new commits would count as a trivial branch on their own, or
  when a Warning fix to prose takes the wording its finding suggested verbatim.
- When the report says the change needed more depth than the run gave it, re-run once on
  the same range at the depth it names. That re-run doesn't count as the once-at-most one.
- After the last run, check each later fix against its finding yourself, and later new work
  against the Definition of Done.
```
