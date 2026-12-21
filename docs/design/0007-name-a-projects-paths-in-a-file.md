# ADR 0007 — Name a project's paths in a file

**Status:** accepted   **Date:** 2026-12-22

## Context
Minnel's hooks, rituals and reviewer look for a project's Definition of Done, backlog, plans,
active-plan pointer and changelog at the methodology's default paths. `CLAUDE.md` can say where they
live instead, and Claude follows it, but a shell hook can't read prose. In a project with another
layout, the plan-recovery hook found no plan and said nothing, and `/minnel:doctor` reported a
missing Definition of Done that was there.

Minnel's existing settings are environment variables under `env` in `.claude/settings.json`. One of
them, `MINNEL_PLAN_POINTER`, already names a path.

## Decision
A project names the paths that differ in `.claude/minnel.json`, a flat JSON object with five
optional keys. `env` keeps the settings that change what a hook does.

- Claude needs the paths as well as the hooks do, and it doesn't see an `env` value unless it runs a
  command to print it. It can read a file.
- The plan-recovery hook, which already runs at each session start and after a compaction, tells
  Claude the paths. The rituals name each default as a default, so they don't each read the file.
  Subagents don't get a session-start hook's output, so the two agents read it themselves.
- An unusable value falls back to the default without a word, because a hook that fails or nags at
  each start is worse than one that uses the default. `/minnel:doctor` reports it.
- `MINNEL_PLAN_POINTER` still works and wins over the file, so no project has to change.

## Consequences
- A project on the default layout needs no file, and sees no change.
- A project with its own layout states a path in two places: `CLAUDE.md`, for people and for Claude
  before a ritual runs, and the paths file. The scaffold writes both; nothing compares them later.
- The rule for a usable path is a `jq` filter that appears in both `plan-recovery.sh` and
  `doctor.sh`, because a project without the plugin copies `plan-recovery.sh` on its own. A change to
  the rule goes in both; `guards.sh` tests each against unusable values.
- The `commit-msg` hook doesn't read the file: git runs it for people without Claude Code or `jq`,
  and it has a `CHANGELOG=` line of its own.
