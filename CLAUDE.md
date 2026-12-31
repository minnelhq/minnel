# Minnel: a file-first operating model for Claude Code

This repository is the methodology itself: reference docs, a CLAUDE.md template, and the
methodology as a Claude Code plugin (`plugin/`). It is a documentation project: the Markdown
source has no build or runtime; `plugin/scripts/tests/all-awks.sh` runs the plugin tests
(`guards.sh`, `commit-msg.sh`) under each installed awk, and `CONTRIBUTING.md` says when to run
it. (The doc site is an *optional* publish build — never a prerequisite for reading or editing
the Markdown; see `docs/design/0002-publish-as-doc-site.md` and ADR 0003.)

## Invariants

- British English throughout (£/€ before figures); dates in ISO `YYYY-MM-DD`.
- Keep this file lean; it loads every turn. Detailed material lives under `docs/`.
- Docs live under `docs/`; the curated changelog stays at the repo root as `CHANGELOG.md`.
- The methodology must stay internally consistent: section cross-references (§N) and
  appendix letters (A–R) are load-bearing — update them together when editing.

## Layout

- `docs/methodology.md` — the main reference (narrative §1–§11).
- `docs/appendices/` — the drop-in artefacts (Appendices A–R), grouped by type; `README.md` indexes
  them and maps each to what the plugin ships.
- `docs/plugin.md` — the plugin guide: installing, configuring, updating and removing Minnel.
- `templates/` — the starter templates: `CLAUDE.template.md` and `architecture.template.md`.
- `plugin/` — the installable plugin, the appendix artefacts packaged; `.claude-plugin/marketplace.json`
  at the root lists it (ADR 0004).
- `CHANGELOG.md` — user-facing changes.
- `docs/backlog.md` — ordered candidate work (§8 / Appendix F); its `## Now (this plan)` section
  is the active-plan pointer (§3).
- `.claude/` — this repo's working agreement and Definition of Done (both under `.claude/rules/`),
  house-voice rule, consistency hook and `add-section` skill.
  The rituals (`/minnel:plan`, `/minnel:accept`, …), the guards and `minnel:code-reviewer` come
  from the plugin, which `.claude/settings.json` enables.
- `mkdocs.yml` + `pyproject.toml`/`uv.lock` — optional doc-site build with Zensical, run with uv
  (ADRs 0002, 0003); `docs/` is the source.

## Conventions

- Commits: Conventional Commits, imperative mood, one concern per commit. The methodology is
  the product, so type by what changed for a reader — `feat` new guidance/artefact, `fix`
  corrected guidance, `refactor` restructuring, `chore` repo plumbing; reserve `docs` for
  trivial infra. A fix for a review finding on the same branch is `fix` too: the retro counts it as
  caught. Types mirror the backlog's feat/fix/debt/chore (§8) and pre-sort into
  CHANGELOG categories at `/minnel:release`.
- Changelog: Keep a Changelog, SemVer, ISO dates. The docs are the product, so changed guidance,
  new appendices, renumbering or re-lettering, template changes and `refactor` restructuring a
  reader would notice are all user-facing, as are changes to the repository's consistency hook.
  A release that changes a scaffold template (`plugin/skills/scaffold/templates/`) opens its entry,
  above the categories, with `**Project files to change:**`: each file by its path in a project, and
  the edit to make there. An update leaves those files alone. Leave out a change that an existing
  project has no use for.
- Internal/private material lives in a gitignored local-notes folder; never name it, describe its
  contents or cite it as evidence in tracked files or commit messages. Refer to it only in
  neutral "local" terminology, and state the evidence itself.
- Prose follows the house voice in `.claude/rules/house-voice.md` (its scope line says where),
  which loads when a Markdown file is read or edited.
- Hand the tests for a new script or hook, or a new behaviour of one, to the
  `minnel:test-writer` subagent. Write in the main conversation only a case that pins a
  surviving mutant, or one whose expected result a probe has already shown.
- A correction that recurs (`/minnel:retro`, `/minnel:wrap`) may mean the documented guidance is
  unclear: propose a fix to `docs/methodology.md` or the template as well as to the config.
- Trial, for the next three plans (set 2026-12-31): at `/minnel:plan`'s Challenge step, also give
  the drafted plan and the task, with nothing else from the conversation, to a fresh read-only
  subagent, and ask what it misses and why it might not be worth doing. Record in the plan's
  Decisions what each pass changed. Delete this line after the third plan.
