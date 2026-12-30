# Methodology appendices

Drop-in artefacts for [the methodology](../methodology.md), grouped by type and split out of the
main document so the narrative (§1–§11) stays readable. A letter is a stable identifier, not a
position — the security checklist is Appendix O (the next free letter when it was added) yet
lives in the skeletons file, with its kind.

- **[subagents.md](subagents.md)** — A code-reviewer, B test-writer
- **[hooks.md](hooks.md)** — C project hooks, Q git `commit-msg` hook
- **[skeletons.md](skeletons.md)** — D plan file, E Definition of Done, F backlog, G ADR,
  H changelog, O security checklist
- **[skills-and-commands.md](skills-and-commands.md)** — I example skill, J /plan, K /accept,
  L /retro, M /release, N /wrap, P /triage, R /premerge

## What the plugin ships

The plugin in `plugin/` ships Appendices A and B, the Appendix C guards, J–N, P and R, and its
`/minnel:scaffold` skill writes D–H into a project (see
the [plugin guide](../plugin-guide.md)). It ships the Appendix Q hook beside the scaffold's
templates. I and O stay as documentation. Piece by piece:

| Methodology piece | Plugin component | Notes |
|---|---|---|
| `code-reviewer`, `test-writer` (Appendix A, B) | `agents/*.md` | `test-writer` ships without its frontmatter `hooks:` block ([field notes](../field-notes.md#plugin-agents-ignore-frontmatter-hooks)) |
| Project hooks + git guard (Appendix C) | `hooks/hooks.json` + `scripts/` | Hook format is identical to `settings.json` |
| `/plan`, `/retro`, `/release`, `/wrap`, `/triage` (Appendices J, L–N, P) | `skills/<name>/SKILL.md` | `disable-model-invocation: true`, so they run only when you name them |
| `/accept` (Appendix K) | `skills/accept/SKILL.md` | No `disable-model-invocation`: Claude runs it before it reports a stage done |
| `/premerge` (Appendix R) | `skills/premerge/SKILL.md` | No `disable-model-invocation`: it writes only the run's record in the plan, and Claude runs it before a merge |
| None: the plugin's own install check | `skills/doctor/SKILL.md` + `scripts/doctor.sh` | `/minnel:doctor`; no `disable-model-invocation`, since it only reports |
| None: the plugin's sweep of auto memory across projects | `skills/vacuum/SKILL.md` + `scripts/memory-folders.sh` | `/minnel:vacuum`; `disable-model-invocation: true`, since it moves notes once you approve |
| None: the plugin's own update notice | `hooks/hooks.json` + `scripts/update-check.sh` | A `SessionStart` hook at startup |
| Plan, Definition of Done, backlog, ADR and changelog skeletons (Appendices D–H) | `skills/scaffold/` | Writes them into the project; a plugin cannot bundle `.claude/rules/` ([field notes](../field-notes.md#a-plugin-cannot-ship-rules)) |
| `CLAUDE.md` starter template (`templates/CLAUDE.template.md`) | `skills/scaffold/` | Writes it into the project as `CLAUDE.md` |
| Architecture document skeleton (`templates/architecture.template.md`) | `skills/scaffold/` | Writes it into the project as `docs/architecture.md`, only if you ask for it |
| Git `commit-msg` hook (Appendix Q) | `skills/scaffold/templates/commit-msg` | A git hook, not a plugin hook: it has to sit in the project's hooks directory to run |
| `add-importer` and similar (Appendix I) | not shipped | An illustration; project-specific procedures stay in the project's `.claude/skills/` |
| Security checklist (Appendix O) | not shipped | A judgement list to run, not an action to automate |

Each shipped artefact also appears in its appendix or in `templates/`, so the document stays
readable without the plugin. This repository's consistency hook compares every pair and flags
drift. Four helper scripts are the exception: Appendices B, C and L name `tests-dir-guard.sh`,
`plan-recovery.sh`, `check-hook.sh` and `config-audit.sh` and say where they sit in the plugin,
rather than reproducing them.

The doctor and the update notice have no appendix at all: `/minnel:doctor`, `doctor.sh` and
`update-check.sh` concern the plugin's own install, so they ship only with it. Nor does the
sweep: `/minnel:vacuum` and `memory-folders.sh` work on Claude Code's own folders across
projects, not on one project's files, so they too ship only with the plugin.
