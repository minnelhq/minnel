<!-- No `paths` frontmatter: this file must load at launch in every session, as CLAUDE.md
     does (§1). A `paths` line would make it load only when a matching file is touched. -->

# Working agreement

These rules govern *how* we work, not what the code does. Global working rules
(worktree hygiene, verify-before-asserting) live in `~/.claude/CLAUDE.md` or
`~/.claude/rules/` and apply alongside these; neither scope automatically overrides the
other, so keep them consistent.

- **Plan before you leap.** If the approach isn't obvious — a structural refactor, or
  anything touching an invariant in `CLAUDE.md` — drop into plan mode and agree the
  approach before editing. This is cheap; use it freely, even for a one-file change.
- **Persist a plan only when it must outlive the session.** Write `docs/plans/<name>.md`
  when the work is multi-stage or won't finish before the context compacts or you stop —
  that is what the file is for (§3). Otherwise do the thinking and skip the file.
- **One plan file, status folded in.** Each plan is a sequence of Stages worked through
  in order; status (current stage, ticked steps, deviations, decisions) lives in the
  same file. After a compaction or restart, resume from the active plan.
- **Review before merge.** Run the `minnel:code-reviewer` subagent with `/minnel:premerge` once on
  the final branch diff before merging to the main branch; there is no second reviewer. Re-run it
  only where that skill says. Here its "code" means the plugin and the template, and a published doc is one
  the Definition of Done's doc-site item names. Check any other fix against its finding yourself,
  and new work after the last re-run against the Definition of Done.
  Keep auto-merge off while Auto-fix, a `/ship` or `/steward` watch, or anything else that pushes
  on its own can push to the pull request: a commit pushed after the review would merge unread.
  Once a pull request has had its review, a retro's fixes go on a new branch, unless they touch
  nothing outside `docs/backlog.md`, `docs/plans/` and `.claude/agent-memory/`.
  Skip the review for a trivial branch: one that touches nothing outside `docs/backlog.md`,
  `docs/plans/` and `.claude/agent-memory/`, or only fixes spelling, punctuation, grammar or
  formatting in Markdown prose (not headings, link targets, code fences or front matter) without
  changing what any line claims.
