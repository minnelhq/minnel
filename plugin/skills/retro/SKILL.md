---
name: retro
description: Run a methodology retro — surface recurring friction, propose config changes and prunings.
allowed-tools: Bash(${CLAUDE_PLUGIN_ROOT}/scripts/config-audit.sh)
disable-model-invocation: true
---

Review what we had to correct during this plan. Read the Corrections section of the
active plan, or of the plan just closed (`docs/plans/archive/`): /wrap adds each
session's there. Add any correction from this session that isn't listed yet. For each
correction that recurred, propose the single most durable fix and say where it belongs:

- a CLAUDE.md invariant or convention,
- a `.claude/rules/` entry,
- a PreToolUse/PostToolUse hook,
- a new or amended subagent or skill.

Count the escaped defects: the `fix` commits, merges left out, that reached the main
branch since the plan's file was added (`git log --follow --diff-filter=A` on it), or
since the last release tag when there is no plan. A fix escaped when what it repairs was
on the main branch before the fix's own branch began. It was caught when it repairs a
commit on its own branch, as a fix from that branch's review does. Tell which from its
body and from `git blame`, at its parent, of the lines it changes, ignoring lines it
touches only in passing, such as the changelog's. Report "N escaped of M fixes since
<ref>", each escaped fix with the commit it repaired, beside the count the last archived
plan's Corrections record. Propose recording this count as a dated Corrections line. If
the commit style has no `fix` type, say so and skip the count.

Then prune. Run `${CLAUDE_PLUGIN_ROOT}/scripts/config-audit.sh` and start from its
output: each file's line count and the paths they name that no longer exist. Read the
files it lists (`CLAUDE.md`, `.claude/rules/`, `.claude/agent-memory/` and my
`~/.claude/` rules, among others) and list each entry that:

- the finished plan made obsolete;
- repeats another entry or a Definition of Done item;
- names a file, flag or version that no longer holds;
- contradicts an entry in another scope (no scope takes precedence, so one must go).

Propose a delete, a merge or a rewrite for each. In an active plan, also propose
deleting each Corrections entry that a proposed fix settles; an archived plan keeps its
entries as a record.

Output the count, then a short list of concrete changes only — no narrative. Do not
apply them; I will review first.
