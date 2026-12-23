<!--
  CLAUDE.md — starter template.
  Drop in at the project root as `CLAUDE.md`, then fill the < > placeholders.

  KEEP THIS LEAN. This file loads on EVERY turn. If something applies to only part
  of the codebase, or only sometimes, it does NOT belong here:
    - conditional / path-specific rules  -> .claude/rules/
    - explanatory architecture           -> docs/architecture.md (linked below)
    - detailed specs and plans           -> docs/plans/
  A good ceiling is roughly one screen. If it grows past that, move things out.
  With no architecture document yet, delete the two pointers to it below and add them
  back with the file.
-->

# <Project name>

<One or two sentences: what this is, who it's for, the single most important constraint.>

## Invariants

<The hard constraints that must hold on EVERY change. Keep these here, in the
always-loaded file — a constraint that lives only behind a link will be violated.
Be specific and short.>
- <e.g. No developer-operated server; all sync is via CloudKit private database.>
- <e.g. All writes go through the double-entry layer; never write a balance directly.>
- <e.g. Minimum deployment target is iOS 18; do not use newer APIs.>

Architecture (components, diagrams, rationale): see `docs/architecture.md`.
Reference it on demand — do not paste it here, and do not `@`-import it (that pulls
the whole document into every turn).

## Commands

<The exact commands Claude should use to verify its work — your verification loop.>
- Build: `<command>`
- Test: `<command>`
- Lint / format: `<command>`
- Run: `<command>`

## Conventions

- <Language, spelling and tone, e.g. British English, direct and terse, in user-facing strings and comments.>
- <Code style: point at the formatter rather than restating its rules.>
- Commit style: <default: Conventional Commits, imperative mood, one concern per commit; name yours if it differs.>
- Changelog: <default: Keep a Changelog with SemVer and ISO dates, `CHANGELOG.md` at the root; name yours if it differs.>
- <Private/working notes: a gitignored path Claude reads when relevant but never commits. Name yours here, or omit if you keep none.>
- <Anything non-obvious about how the project is laid out.>

## Active plan

<One pointer names the live plan, so a cold-start session resumes the right one. Keep one
of the two lines below. With a backlog (the default), keep the first: it never changes.
Without one, keep the second and update it as plans start and finish. It names only the
file; the plan's own status line carries the stage.>
The active plan is named under "Now (this plan)" in `docs/backlog.md`.
docs/plans/<task-name>.md

## Working agreement

These rules govern *how* we work, not what the code does. Global working rules
(worktree hygiene, verify-before-asserting) live in `~/.claude/CLAUDE.md` or
`~/.claude/rules/` and apply alongside these; neither scope automatically overrides the
other, so keep them consistent.

- **Plan before you leap.** If the approach isn't obvious — a structural refactor, or
  anything touching an invariant in `CLAUDE.md` — drop into plan mode and agree the
  approach before editing. This is cheap; use it freely, even for a one-file change.
- **Persist a plan only when it must outlive the session.** Write `docs/plans/<name>.md`
  when the work is multi-stage or won't finish before the context compacts or you stop —
  that is what the file is for. Otherwise do the thinking and skip the file.
- **One plan file, status folded in.** Each plan is a sequence of Stages worked through
  in order; status (current stage, ticked steps, deviations, decisions) lives in the
  same file. After a compaction or restart, resume from the active plan.
- **Review before merge.** Run the `minnel:code-reviewer` subagent with `/minnel:premerge`
  (`code-reviewer` and `/premerge` if you copied Appendices A and R instead of installing the
  plugin) once on the final branch diff before any merge to the main branch, not after every
  change. Re-run it only where that skill says; check any other fix against its finding
  yourself, and new work after the last re-run against the Definition of Done. <Keep one:
  "There is no second reviewer; this is it." or "The subagent runs before the human review.">
  <Optional: "Pass `model: <alias>` when you start it.", e.g. `sonnet` (an alias, not a
  full ID), to run it on that model; delete to let `/minnel:premerge` run a light review on
  Sonnet and the rest on the main session's model.> Keep auto-merge off while Auto-fix, a
  `/ship` or `/steward` watch, or anything else that pushes on its own can push to the pull
  request: a commit pushed after the review would merge unread. Commit the
  reviewer's memory notes (`.claude/agent-memory/`) on the branch: in a worktree,
  uncommitted notes are lost when the worktree is removed.
  <Optional: name the trivial branches that skip review, e.g. typo-only prose
  fixes; delete if none do.>
- **Verify, don't assume.** Run the commands in `CLAUDE.md` to confirm a change works,
  and check it against the Definition of Done, before reporting it done.

## Where to find more

- Architecture: `docs/architecture.md`
- Design decisions (ADRs): `docs/design/`
- Plans (with folded status): `docs/plans/`
- Backlog: `docs/backlog.md`
- Changelog (user-facing, curated): `CHANGELOG.md` (repo root)
- Conditional rules + Definition of Done: `.claude/rules/`
- Subagents: `.claude/agents/` (`code-reviewer`, `test-writer`), or the plugin's
  `minnel:code-reviewer` and `minnel:test-writer`
- Skills (procedures and rituals): `.claude/skills/`, or the plugin's `/minnel:<name>`;
  older-format commands in `.claude/commands/`

<!--
  Maintenance: treat this file as a living spec. When a rule goes stale, delete it —
  a contradicted instruction is worse than a missing one.
-->
