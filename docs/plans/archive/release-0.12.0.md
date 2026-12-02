# Plan: 0.12.0   (approved 2026-12-02)

**Status:** done (2026-12-02) — `test-writer` improved, worktree roots fixed and the
plan-recovery hook shipped; Stage 3's live check ran headless, not interactive.

## Goal
Ship the three items the backlog put under 0.12.0: a `test-writer` that earns its place, the
plugin's scripts finding the right root in worktree sessions, and a plan-recovery hook.

## Out of scope
- `/minnel:doctor`, the paths file and the `PostToolUse` check hook: other backlog items.
- A `PostCompact` hook.
- Cutting 0.12.0. The maintainer cuts releases.

---

## Stage 1 — `test-writer` earns its place   [done]
- [x] Rewrite the prompt in the plugin's agent and Appendix B's copy (keeping its `hooks:`
      block): find the test command in the DoD or `CLAUDE.md`, follow the existing tests'
      framework and layout, keep tests offline and deterministic unless the project allows
      otherwise, write a failing test first for a reported bug, and never weaken an assertion to
      get a pass — files: `plugin/agents/test-writer.md`, `docs/appendices/subagents.md`
- [x] Check §4's roster row and `docs/plugin.md`'s description still match
- [x] CHANGELOG `Changed` line
- Acceptance: the agent's body and Appendix B's body are identical apart from the `hooks:` block;
  `claude plugin validate plugin` and `claude plugin validate .` pass.

## Stage 2 — worktree roots in the plugin's scripts, and §6   [done]
- [x] `tests-dir-guard.sh` takes its root from the edited file's own checkout when that checkout
      shares its git common directory with `CLAUDE_PROJECT_DIR`, as the repository's consistency
      hook does; without git it behaves as before — files: `plugin/scripts/tests-dir-guard.sh`
- [x] `config-audit.sh` takes its root from the current directory's checkout when it shares the
      repository with `CLAUDE_PROJECT_DIR` — files: `plugin/scripts/config-audit.sh`
- [x] `guards.sh` cases for a worktree outside the main checkout and one under
      `.claude/worktrees/`, an unrelated repository, and `config-audit.sh` in a worktree
- [x] §6 says what `CLAUDE_PROJECT_DIR` names in a worktree session and where a hook should take
      its root from; the prose `guard-changes.md` lists follows
- [x] CHANGELOG `Fixed` lines
- Acceptance: `plugin/scripts/tests/all-awks.sh` passes; `sh -n` and `bash -n` are clean; each
  new case fails with its fix reverted.

## Stage 3 — plan-recovery hook   [done]
- [x] `plugin/scripts/plan-recovery.sh`: on `SessionStart` (startup, resume, clear, compact) print
      the active plan's path and current stage; on `PreCompact` ask the summary to keep them.
      Root from the input's `cwd`; pointer from the backlog's Now section, or `CLAUDE.md`'s
      Active plan section, or `MINNEL_PLAN_POINTER`; `MINNEL_PLAN_RECOVERY=off` turns it off —
      files: `plugin/scripts/plan-recovery.sh`, `plugin/hooks/hooks.json`
- [x] `guards.sh` cases for each pointer and stage form, the off switch, a worktree `cwd` and the
      `PreCompact` output
- [x] §3's last paragraph and §6's lifecycle bullet say what the hook does and that `PreCompact`
      can only steer the summary; the plugin's install list, READMEs and descriptions name it
- [x] CHANGELOG `Added` and `Fixed` lines
- Acceptance: all-awks and both plugin validations pass; `zensical build --strict` is clean; a
  manual check in an interactive session shows the line at startup and after `/compact`
  (checked 2026-12-02, headless: see Deviations).

## Stage 4 — review   [done]
- [x] `minnel:code-reviewer` on the branch diff, findings fixed, Definition of Done walked
- Acceptance: no Critical finding outstanding; every DoD item has its evidence.

---

## Deviations
- 2026-12-02, Stage 1 — §4's roster row listed `test-writer`'s tools without `Grep` and
  `Glob`, which the agent has; corrected with the row's new description. Its backlog line was
  deleted with Stage 2's.

- 2026-12-02, review — no Critical findings. Fixed its five Warnings: the plan-recovery hook
  prints plan text with `printf` (a `\c` in a stage heading cut the line under `echo`), takes
  its root from `cwd` only when that checkout shares the project's repository, and has a case
  for `[current]` after an earlier unstarted stage; the git fixtures in `guards.sh` ignore the
  caller's git config; Appendix C says how to copy and wire the hook. Also taken: the `fork`
  matcher, skipping a `README.md` pointer, rejecting a raw `..` before git resolves it, wording
  in §3 and §6, and two backlog figures from the triage.
- 2026-12-02, re-review — the hook still took a `cwd` checkout when the project wasn't a git
  repository; that arm is gone, with a case. Also: dead `..` patterns cut from the guard,
  Appendix C's snippet shown as a `settings.json` excerpt, §3 names a forked session.
- 2026-12-02, Stage 3 — the live check ran headless, not interactive: `claude -p` with
  `--plugin-dir plugin` and no tools, on Claude Code 2.1.332. At startup the hook's line reached
  the context and the model quoted it without reading a file. `/compact` on the resumed session
  ran `PreCompact:manual` (in the hooks debug log) and `SessionStart:compact`, and the compaction
  summary named the plan; asked again after it, the model gave the plan and stage from both.
- 2026-12-02, Stage 4 — after the review, the changelog's Unreleased and released sections were
  shortened, and the retro added three checks to this repo's Definition of Done (worktree roots,
  `printf`, wiring a script without the plugin), a 0.13.0 triage item and a reviewer note. These
  commits get a reviewer run of their own before merge.

## Decisions
- 2026-12-02 — keep `test-writer` and improve it, rather than drop it — because dropping it would
  retire Appendix B and remove §4's example of a write-scoped agent with a guard.
- 2026-12-02 — the plan-recovery hook injects from `SessionStart`, not `PreCompact` — because
  Claude Code's hooks reference says `PreCompact` stdout becomes instructions for the compaction
  summary, while `SessionStart` (matcher `compact`) adds its output to context.
- 2026-12-02 — in 0.13.0, let Claude run `/accept` rather than fold it into the plan-recovery
  line and the DoD rule — because it is read-only and the plan's state shows when it is due; the
  other six rituals have side effects or timing that stay the user's.
