---
name: feedback-check-hook-review
description: Probes for the PostToolUse check hook (check-hook.sh, MINNEL_CHECK_COMMAND) and doctor.sh's main-checkout matching, plus the subfolder-project root class shared by every plugin script
metadata:
  type: feedback
---

Split from [[feedback-plugin-scripts-review]] on 2026-12-02 (feat/release-0.14.0 review).

- **`check-hook.sh`** (PostToolUse, `Write|Edit|MultiEdit`, since the 0.14.0 branch). Runs
  `MINNEL_CHECK_COMMAND` with `sh -c` in the edited file's toplevel when it shares the project's
  `--git-common-dir`; outside git, in `$CLAUDE_PROJECT_DIR` for files under it. Failure: exit 2,
  command, status, `tail -n 30`. Failure mark at `git rev-parse --git-path minnel-check-failed`
  (per worktree). Probes that found gaps: a project that is a *subfolder* of its repository (the
  command runs at the repo toplevel, and edits elsewhere in the repo trigger it); no `jq` (FILE and
  CWD read as empty, so it runs in the project root for every edit, and the "passes again" branch
  deletes the mark then dies on `jq`); a worktree's symlinked local-notes folder (runs in the main
  checkout). Mutations that survived guards.sh on review: reading a relative path against the
  project instead of `cwd` (the case sets `cwd` = project), and dropping `2>&1` (the test command
  writes only stdout). Hook defaults: `timeout` 600 s for command hooks; async results arrive next
  turn, but `asyncRewake` wakes Claude on exit 2 (hooks.md, 2026-12-02).
- **`doctor.sh` main-checkout matching** (same branch). Project-scope entries match the first
  `git worktree list` entry (`MAIN_P`, falling back to `ROOT_P` outside git); a worktree's own
  project entry and a gone folder are OK lines. On review, deleting the `MAIN_P` fallback and
  matching local scope against `MAIN_P` both survived: no project-scope case in a non-git project,
  no local-scope case in a worktree.
- **Fixed in ff8a873** (re-review 2026-12-02): check-hook now appends the project's
  `--show-prefix` to the edited checkout's toplevel and skips edits outside it; exits without jq;
  `timeout: 120` in hooks.json. Mutations (drop prefix, drop the subfolder scope, drop the jq
  check, the two doctor ones above) each fail a case. Open: Claude Code's docs say a timed-out
  hook is cancelled and its output discarded, not whether the `sh -c` child dies, so "stops a
  command after two minutes" was unverified.
- **Subfolder-project class.** `doctor.sh`, `config-audit.sh` and `plan-recovery.sh` still
  switch ROOT to `--show-toplevel`, so a session started in a repo subfolder
  (`CLAUDE_PROJECT_DIR` = the subfolder) reads at the repo root. `tests-dir-guard.sh` and (since
  ff8a873) `check-hook.sh` use `--show-prefix`. Probe any new root switch with a `mono/sub` project.

**Why:** the check hook runs arbitrary project commands on every edit, so where it runs matters
more than for the read-only scripts; these gaps only showed under execution.
**How to apply:** any diff touching `check-hook.sh` or doctor's install matching. Mutate in a
`git archive` copy with a script (see [[feedback-review-from-archive]]); run each probe with
`sh` as Claude Code does.
