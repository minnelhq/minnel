# Plan: 0.11.0 fixes   (approved 2026-12-02)

**Status:** done (2026-12-02) — all three stages complete; the review found no Critical issues
in the branch, and its Warnings are fixed.

## Goal
Ship the three fixes the backlog put under 0.11.0: make the consistency hook check edits made in a
desktop-app worktree session, correct §11's claim about what the working agreement gates, and
have the template name the plugin's reviewer in full.

## Out of scope
- The same root assumption in the plugin's `tests-dir-guard.sh` and `config-audit.sh`, and the
  methodology's guidance on hook paths in worktrees: in the backlog under Unscheduled.
- Cutting 0.11.0. The maintainer cuts releases.

---

## Stage 1 — consistency hook in worktree sessions   [done]
Cause (2026-12-02): in a worktree session started from the desktop app, or one that entered a
worktree with `EnterWorktree`, Claude Code runs project hooks from the main checkout and sets
`CLAUDE_PROJECT_DIR` to the main checkout's root (Claude Code's worktrees docs, "What worktrees
share with the main checkout"). The hook takes that as its root, so a file in
`.claude/worktrees/<name>/` looks like it is under `.claude/` and is skipped with exit 0. Run by
hand with the worktree as `CLAUDE_PROJECT_DIR`, it flags the same edit.
- [x] Take the root from the edited file's own checkout, and only when that checkout belongs to
      the same repository as `CLAUDE_PROJECT_DIR` — files: `.claude/hooks/docs-consistency.sh`
- [x] Say in the header comment how the root is found, and why
- Acceptance: with `CLAUDE_PROJECT_DIR` set to the main checkout, a drifted template in a worktree
  exits 2 and a clean one exits 0; the same holds with the worktree as `CLAUDE_PROJECT_DIR`; a
  file in another repository, a file outside any repository and an out-of-scope file exit 0;
  `sh -n` is clean; every in-scope file still exits 0.

## Stage 2 — §11's claim   [done]
- [x] Credit the git guard's push prompt, and the human at irreversible actions, instead of the
      working agreement — files: `docs/methodology.md`
- Acceptance: §11 names only what something in the repo does; the doc site builds strictly.

## Stage 3 — name the plugin's reviewer in the template   [done]
- [x] Name `minnel:code-reviewer` first in the review bullet, in both template copies — files:
      `templates/CLAUDE.template.md`, `plugin/skills/scaffold/templates/CLAUDE.md`
- Acceptance: the pair is identical; all-awks and both plugin validations pass.

---

## Deviations
- 2026-12-02, Stage 2 — §11 says the git guard asks before each push "by default": the
  push prompt is a setting (`MINNEL_GIT_GUARD_PUSHES`: allow, ask or block).
- 2026-12-02, review — the Definition of Done skeleton pair named the bare `code-reviewer` too,
  so a scaffolded project's DoD disagreed with its `CLAUDE.md`; fixed with the template. The
  hook fix gets a changelog line, as every earlier change to the hook has.

## Decisions
- 2026-12-02 — the hook finds its root from the edited file, not from the hook input's `cwd` —
  because the edited file's checkout is what the checks must read, and it is right whichever
  directory the session started in.
