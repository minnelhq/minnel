# Roll your own plugin

*How to package a Claude Code setup as a plugin, with Minnel's own plugin as the example. Companion to "Minnel: a file-first operating model for Claude Code". Last updated 2026-12-30.*

This page is for someone packaging their own agents, hooks and skills as a plugin. To install and use Minnel's plugin, see the [plugin guide](plugin-guide.md).

---

## Why this is the endpoint, not an extra

Everything the methodology builds lives scattered across a project's `.claude/` directory and `settings.json`: the `code-reviewer` and `test-writer` subagents, the git and format hooks, the `.claude/rules/` Definition of Done, the ritual commands (`/plan`, `/accept`, `/retro`, `/release`, `/wrap`, `/triage`) and the skills. That works for one repo. The moment you want the same setup in a second project, you are copy-pasting, and the copies drift.

A **plugin** is the smallest unit of distribution for a Claude Code setup: one directory that bundles agents, skills, hooks, and MCP wiring, with a small manifest, installable into any project in one step. So the practical payoff is that your operating model stops being per-project scaffolding and becomes one versioned thing you drop in anywhere.

The strategic payoff matters more, and it is the reason to treat this as the natural conclusion of the whole exercise. A methodology aimed at experienced engineers travels further as an *installable, opinionated harness* ("here is my Claude Code operating model, `plugin install` it") than as a document of principles. For a methodology meant for others, the plugin is what people adopt and the document explains why.

> **Versioning note.** Plugin mechanics move quickly, and Anthropic's plugin docs keep up with them. The general rules below were checked against those docs on 2026-12-30, on Claude Code 2.1.358. A rule we tested ourselves gives its own version and date. Update Claude Code if `claude plugin` is not recognised.

---

## The shape of a plugin

Anthropic documents the mechanics, and this page doesn't repeat them:

- [Create a plugin](https://code.claude.com/docs/en/plugins/create) walks from an empty directory to a working plugin, and [Add components to a plugin](https://code.claude.com/docs/en/plugins/components) covers each kind of component.
- The [plugin manifest reference](https://code.claude.com/docs/en/plugins/manifest-reference) has every `plugin.json` field and the [standard layout](https://code.claude.com/docs/en/plugins/manifest-reference#standard-layout): the folder each kind of component is found in.
- The [example plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/example-plugin) in Anthropic's official marketplace is a small one to copy from: two skills, a command in the older format and an MCP server. It has no agents or hooks. Beside it, [`plugin-dev`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/plugin-dev) is a plugin whose skills guide you through writing one.

Claude Code prefers **convention over configuration**: get the directory shape right and components are discovered automatically. This repository's plugin is a larger example, with agents, hooks and the scripts they call:

```
plugin/
├── .claude-plugin/
│   └── plugin.json          # Manifest: name, description, author, licence
├── agents/                  # Subagents, one .md file each
│   ├── code-reviewer.md
│   └── test-writer.md
├── skills/                  # One subdirectory per skill
│   ├── plan/SKILL.md        # the six rituals
│   ├── accept/SKILL.md
│   ├── retro/SKILL.md
│   ├── release/SKILL.md
│   ├── wrap/SKILL.md
│   ├── triage/SKILL.md
│   ├── premerge/SKILL.md    # starts the pre-merge review
│   ├── doctor/SKILL.md      # checks the install
│   ├── vacuum/SKILL.md      # sweeps auto memory across projects
│   └── scaffold/            # writes the project files
│       ├── SKILL.md
│       └── templates/       # includes commit-msg, the Appendix Q git hook
├── hooks/
│   └── hooks.json           # Same format as settings.json hooks
└── scripts/                 # Hook scripts, the retro's audit, the doctor, the sweep
    ├── bash-guard.sh
    ├── git-guard.sh
    ├── command-segments.awk # splits a command line for the two guards
    ├── tests-dir-guard.sh
    ├── config-audit.sh      # read-only; /retro runs it before pruning
    ├── plan-recovery.sh     # names the active plan at start and compaction
    ├── check-hook.sh        # runs the project's check after each edit
    ├── update-check.sh      # says at startup when a newer release is out
    ├── doctor.sh            # read-only; /doctor runs it
    ├── memory-folders.sh    # read-only; /vacuum starts from it
    └── tests/
        ├── guards.sh        # the guards, the hooks and the read-only scripts
        ├── commit-msg.sh    # the commit-msg hook in throwaway repositories
        ├── all-awks.sh      # runs both under each installed awk
        ├── mutate.sh        # checks a case notices each behaviour removed
        └── mutate.py        # the runner mutate.sh starts
```

Four rules prevent the usual silent failures. Anthropic's docs state the first three:

- **Component folders live at the plugin root, never inside `.claude-plugin/`.** Only `plugin.json` goes there, and components saved beside it don't load ([Plugin layout](https://code.claude.com/docs/en/plugins/create#plugin-layout)).
- **Use `${CLAUDE_PLUGIN_ROOT}` for every path inside the plugin.** Quote it in a hook command, as in `"${CLAUDE_PLUGIN_ROOT}"/scripts/git-guard.sh`, so an install path with a space still runs ([Environment variables](https://code.claude.com/docs/en/plugins/manifest-reference#environment-variables)).
- **Prefer `skills/` to `commands/`.** The docs call `commands/` the older format ([Commands](https://code.claude.com/docs/en/plugins/components#commands)); it still loads. A skill with `disable-model-invocation: true` runs only when you invoke it by name ([Control who invokes a skill](https://code.claude.com/docs/en/skills#control-who-invokes-a-skill)), which is the property the methodology's skills and commands section (§10) wants from a ritual that writes or runs at a moment you choose.
- **`.claude/rules/` is not a plugin component directory.** Rules load from the *project*, not from a plugin. The docs don't say so outright: their standard layout lists no rules folder, and they do say a `CLAUDE.md` at the plugin root isn't loaded. Tested on Claude Code v2.1.181 (2026-06-19): with a test plugin enabled, its bundled `rules/` (and `.claude/rules/`) never fired while its commands did. On 2.1.358 (2026-12-30), `claude plugin details` listed no rules for a plugin that held both folders. So ship project conventions (the Definition of Done especially) as a skill that writes them into the project, as this plugin's scaffold does, or as instructions in the agents that need them.

After install, a plugin's skills are **namespaced** under the plugin name, e.g. `/my-methodology:retro`, and its agents become `my-methodology:<agent>`. That avoids collisions with a project's own.

---

## What to package, and what to leave out

How this plugin maps the methodology's appendices and its templates:

| Methodology piece | Plugin component | Notes |
|---|---|---|
| `code-reviewer`, `test-writer` (Appendix A, B) | `agents/*.md` | See the agent caveat below |
| Project hooks + git guard (Appendix C) | `hooks/hooks.json` + `scripts/` | Hook format is identical to `settings.json` |
| `/plan`, `/retro`, `/release`, `/wrap`, `/triage` (Appendices J, L–N, P) | `skills/<name>/SKILL.md` | `disable-model-invocation: true`, so they run only when you name them |
| `/accept` (Appendix K) | `skills/accept/SKILL.md` | No `disable-model-invocation`: Claude runs it before it reports a stage done |
| `/premerge` (Appendix R) | `skills/premerge/SKILL.md` | No `disable-model-invocation`: it writes only the run's record in the plan, and Claude runs it before a merge |
| None: the plugin's own install check | `skills/doctor/SKILL.md` + `scripts/doctor.sh` | `/minnel:doctor`; no `disable-model-invocation`, since it only reports |
| None: the plugin's sweep of auto memory across projects | `skills/vacuum/SKILL.md` + `scripts/memory-folders.sh` | `/minnel:vacuum`; `disable-model-invocation: true`, since it moves notes once you approve |
| None: the plugin's own update notice | `hooks/hooks.json` + `scripts/update-check.sh` | A `SessionStart` hook at startup |
| Plan, Definition of Done, backlog, ADR and changelog skeletons (Appendices D–H) | `skills/scaffold/` | Writes them into the project; a plugin cannot bundle `.claude/rules/` |
| `CLAUDE.md` starter template (`templates/CLAUDE.template.md`) | `skills/scaffold/` | Writes it into the project as `CLAUDE.md` |
| Architecture document skeleton (`templates/architecture.template.md`) | `skills/scaffold/` | Writes it into the project as `docs/architecture.md`, only if you ask for it |
| Git `commit-msg` hook (Appendix Q) | `skills/scaffold/templates/commit-msg` | A git hook, not a plugin hook: it has to sit in the project's hooks directory to run |
| `add-importer` and similar (Appendix I) | not shipped | An illustration; project-specific procedures stay in the project's `.claude/skills/` |
| Security checklist (Appendix O) | not shipped | A judgement list to run, not an action to automate |

Each shipped artefact also appears in its appendix or in `templates/`, so the document stays readable without the plugin. This repository's consistency hook compares every pair and flags drift. Four helper scripts are the exception: Appendices B, C and L name `tests-dir-guard.sh`, `plan-recovery.sh`, `check-hook.sh` and `config-audit.sh` and say where they sit in the plugin, rather than reproducing them. The doctor and the update notice have no appendix at all: `/minnel:doctor`, `doctor.sh` and `update-check.sh` concern the plugin's own install, so they ship only with it. Nor does the sweep: `/minnel:vacuum` and `memory-folders.sh` work on Claude Code's own folders across projects, not on one project's files, so they too ship only with the plugin.

**One important agent caveat.** An agent that loads from a plugin ignores `hooks`, `mcpServers`, `permissionMode` and `initialPrompt` in its frontmatter; the docs list the fields it does support ([Frontmatter fields in plugin agents](https://code.claude.com/docs/en/plugins/components#frontmatter-fields-in-plugin-agents)). So the `test-writer` agent's frontmatter `PreToolUse` guard (Appendix B) will not travel inside the plugin. This plugin moves that guard to `hooks/hooks.json`. A `PreToolUse` hook receives `agent_type` when a subagent makes the call ([common input fields](https://code.claude.com/docs/en/hooks#common-input-fields)), here the plugin's own `minnel:test-writer`, so `tests-dir-guard.sh` acts on that agent's edits and lets every other edit through.

**Curate, do not dump.** The fastest way to build a bad plugin is to copy your whole `.claude/` directory into it. That carries your machine-specific paths, personal endpoints, and experiment-grade half-skills into something other people install. A plugin is a product, not a backup of your setup. Decide deliberately what is general (ships) versus what is project-specific or personal (stays local). This repository's own `.claude/`, tuned for a documentation project, stays out of the plugin for that reason.

---

## Migration path (you already have most of it)

If the methodology is already running in a project, conversion is mechanical. Anthropic's walk-through, [Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup), has the commands: make the plugin directory and its manifest, copy `agents/`, `skills/` and `commands/` to the plugin root, move the `hooks` object from your settings file into `hooks/hooks.json`, then load the plugin with `--plugin-dir` and try each component. It also says what to delete from `.claude/` afterwards, so no hook runs twice. Four things to add to it:

1. **Turn commands into skills.** The walk-through copies `.claude/commands/` as it is. Make each `.claude/commands/<name>.md` a `skills/<name>/SKILL.md` instead, keeping `disable-model-invocation: true` where the command has it. Positional arguments count from zero (`$0` is the first, `$1` the second), so prefer `$ARGUMENTS` where one argument is expected.
2. **Rewrite script paths** in the moved hooks to `${CLAUDE_PLUGIN_ROOT}/...`. Move any agent frontmatter hooks into `hooks/hooks.json` too, since a plugin's agents ignore them.
3. **Check what loaded** before you start a session. `claude plugin validate ./my-methodology` checks the manifest, and `claude --plugin-dir ./my-methodology plugin details my-methodology` lists the skills, agents and hooks it found. Run each component once in a scratch project before you trust it.
4. **Publish through a marketplace** when you want others to install it: a `.claude-plugin/marketplace.json` that lists the plugin and points at its source ([Publish through your own marketplace](https://code.claude.com/docs/en/plugins/publish#publish-through-your-own-marketplace)). The plugin can sit in a subdirectory of the repository, as this one does in `./plugin`. Installers then run `claude plugin install my-methodology@your-marketplace`.

---

## Recommended sequencing

Don't build the whole plugin up front. Run the methodology unpackaged in one real project until the agents, hooks, and a handful of skills have earned their place through use. The retro habit (§8) tells you which pieces are worth keeping. *Then* package the proven set. A plugin assembled from battle-tested components is a product; one assembled from speculation is a liability you have to maintain.

When you package it for others, the plugin and the document are a pair: ship the plugin as the adoptable artefact, keep the document as the rationale that explains *why* each component is shaped the way it is. The document earns trust; the plugin earns adoption.
