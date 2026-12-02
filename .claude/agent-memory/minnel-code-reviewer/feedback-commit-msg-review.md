---
name: feedback-commit-msg-review
description: Probes for the Appendix Q commit-msg hook and its commit-msg.sh tests — real git commits, sh -e under Husky, merge-title forms, config isolation
metadata:
  type: feedback
---

Split from [[feedback-plugin-review]] on 2026-12-02. The hook is
`plugin/skills/scaffold/templates/commit-msg` (2026-11-25 shape).

- **Probe with real `git commit` runs** in throwaway repos via `core.hooksPath`, under `sh` and a
  `#!/bin/dash` copy, from a script written with the Write tool. Cases that showed defects or
  gaps: a *new* commit reusing HEAD's subject (`fix: lint` twice) passes with no changelog line,
  because the amend leg can't tell an amend from a new commit (git exports `GIT_AUTHOR_DATE`,
  which an amend keeps from HEAD: observed on 2.54, a possible signal); `git merge --squash`'s
  "Squashed commit of the following:" and a conflicted revert-of-revert's `Reapply "…"` are
  git-written yet refused; `core.commentChar`; `-v` with an empty message; `echo "$MSG"` under
  dash eats `\c`. `git revert`/`cherry-pick` don't run commit-msg at all, so "every commit in the
  clone" over-claims.
- **Husky.** v9 sets `core.hooksPath` to the generated, gitignored `.husky/_` (read from husky
  9.1.7's `index.js`), so "copy into the directory core.hooksPath names" overwrites its stub. Its
  `_/h` runner calls `sh -e .husky/<hook> "$@"` (read from the registry tarball's `husky` file), so
  probe the hook under `sh -e` too: a bare `X=$(git config unset.key)` exits 1 there and refused
  every commit (re-review, 2026-11-25). `git check-ignore .husky/_` reports *not* ignored (its `*`
  is inside it); check a file path in it.
- **Merge titles** come in plurals (`Merge tags`, `Merge commits`, `Merge remote-tracking
  branches`) and `git pull <url>` of HEAD writes `Merge <url>`; an allow-list needs each, with a
  test per form. An "empty message, leave it to git" exit also passes `git commit -m '#42 x'` (no
  editor, so git keeps the line).
- **Signing and vacuous tests.** `log.showSignature` only adds output for a signed HEAD
  (`gpg.format ssh` with `ssh-keygen` is enough to test it). A test whose setup commit can fail
  (signing) passes vacuously if the staged change still satisfies the hook: break the setup
  (`GIT_CONFIG_COUNT=1` with `gpg.ssh.program` pointing at a script that exits 1) and rerun the
  mutant.
- **Config isolation (since f41f2a0, 2026-11-25).** `commit-msg.sh` exports
  `GIT_CONFIG_GLOBAL=/dev/null` and `GIT_CONFIG_NOSYSTEM=1`, so probe a hostile config through
  `HOME=<dir>` with a `.gitconfig` (`core.commentChar = ";"` failed main's comment-lines case and
  passes since), not through `GIT_CONFIG_GLOBAL`, which the script overrides. `guards.sh` isolates
  the same way since 7e1f2b6 (2026-12-02); its fixtures pass identity with `-c user.name/email`.
  Still rerun it with `HOME=<dir>` holding `commit.gpgsign=true`, `gpg.program=false` whenever it
  gains a `git commit`. This machine sets a global `core.hooksPath` (2026-11-25).

**Why:** the hook runs inside git with the user's config and other hook managers, and its gaps
showed only in real commits.
**How to apply:** any diff touching the Appendix Q hook, its scaffold copy or `commit-msg.sh`.
