---
name: project-session-concurrency-guidance
description: Sessions and git hygiene (§9) shared-checkout and single-owner guidance, the field notes' worktree and .worktreeinclude notes, the trust boundary's (§11) other-sessions-as-input; worktree-list misreading, desktop default, what .worktreeinclude copies
metadata:
  type: project
---

First checked 2026-11-22 (PR #9); re-verify before relying on it. Since 2026-12-02 (branch
refactor/simplify-methodology) the version-dependent detail below lives in `docs/field-notes.md`,
and sessions and git hygiene (§9) and context architecture (§1) keep a sentence and a link to it.

- **Desktop worktrees.** The field notes' "Worktree defaults" say the desktop app's Worktree option
  is off by default. That matched `code.claude.com/docs/en/desktop` on 2026-11-22; re-fetch before
  trusting it.
- **`git worktree list`** lists checkouts and their branches, not sessions; two sessions in one
  checkout show as one entry. Wording saying it reveals "which branch each session holds" is wrong.
- **The approval rule** is stated in "One owner for shared state" in sessions and git hygiene (§9)
  and in the trust boundary's (§11) "Other sessions as input" ("the user who owns the work, in that
  user's own session"). When one changes, check the other. Don't flag divergence from the user's
  personal global rule, which isn't repo text.
- **`.worktreeinclude` (field notes, "Copying gitignored files").** Docs (`worktrees.md`, "Copy gitignored files into worktrees"): it
  applies to every worktree Claude Code creates with git (`--worktree`, subagent worktrees,
  desktop), and a `WorktreeCreate` hook replaces it. Read from the 2.1.330 binary (inferred, not
  observed): the copy runs only at creation, never on reuse; candidates come from
  `git ls-files --others --ignored --exclude-standard`, so `.git/info/exclude` counts; the file is
  read from the main checkout's root, tracked or not; symlinked entries are skipped with a warning.
  Deliberately unsaid there: the `WorktreeCreate` bypass and no-copy-on-reuse; don't re-raise
  unless the text starts claiming otherwise. Technique: `strings -n 8 <binary> | grep -n
  worktreeinclude`, then print context with Python (BSD grep caps `{0,N}` at 255).
- **Nested repos (2026-11-24).** The field notes say a listed folder that is its own git
  repository isn't copied (observed on 2.1.330) and suggest symlinking it from a `SessionStart`
  hook. Whenever the docs recommend a symlink, check the ignore rule: a pattern with a trailing
  slash (`notes/`) matches directories only, so the link shows as untracked and can be committed;
  `notes` ignores it (verified in a scratch repo).
- **Observed vs documented (2026-12-02).** Only two `.worktreeinclude` claims were observed on
  2.1.330 (a nested repo isn't copied; an untracked file listed in `.git/info/exclude` is still
  read). The rest came from the docs or the binary. A field-note header "Observed on v2.1.330"
  over the whole note over-claims; check the header against these.

- **Agent memory in worktrees (2026-12-01, v2.1.332).** A worktree session's `project`-scope memory
  resolves to that worktree's `.claude/agent-memory/` (this reviewer's own memory path showed it),
  so uncommitted notes go with the worktree. Guidance in context architecture's (§1) "Treat the
  memory directory" paragraph (the detail in the field notes) and the template pair's "Review before
  merge" bullet (after the `<Keep one>` placeholder). `local` scope (`.claude/agent-memory-local/`,
  per the sub-agents docs) is also in the checkout and can't be committed. Declined deliberately on
  2026-12-01: mentioning `local` scope, and adding the rule to this repo's own `CLAUDE.md`. Re-raise
  only if the text starts claiming `project` notes are the only ones at risk, or this repo's
  CLAUDE.md gains a memory-commit rule of its own.

**Why:** these were the defects found on the first reviews of the shared-checkout guidance.
**How to apply:** when sessions and git hygiene (§9), the trust boundary (§11) or the field notes'
worktree notes are edited again, check these points first.
