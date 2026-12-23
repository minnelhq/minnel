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
