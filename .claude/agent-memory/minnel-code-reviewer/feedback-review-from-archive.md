---
name: feedback-review-from-archive
description: Review a branch from git objects, not the working tree — other sessions switch the shared checkout mid-review
metadata:
  type: feedback
---

Read and test the branch under review from git objects (`git show <branch>:<path>`, or
`git archive <branch> | tar -x -C <scratchpad>/x`), not from the working tree. Before merge, also
`git fetch` and run `git merge-tree --write-tree --name-only origin/main <branch>` to catch
conflicts with work merged since the branch point.

**Why:** in the 2026-11-23 `feat/plugin` review, another session switched the shared checkout to a
different branch partway through, so later reads of `plugin/` failed and a doc "changed on disk".
The same review found `origin/main` had moved (backlog and CHANGELOG), so the branch no longer
merged cleanly and some new backlog items contradicted the branch's design.

**Stale local `main`.** The reviewer's step 1 says `git diff main...HEAD`, but a worktree's local
`main` is often behind `origin/main`: on 2026-11-23 (backlog-triage-8e25d5) local `main` sat one
merge behind, so `main...HEAD` showed 33 files, most of them PR #23's, against a 2-file branch.
Always `git fetch`, compare `git rev-parse main origin/main`, and diff `origin/main...HEAD`.

**Greps against a commit.** Run `git grep -nE '<pattern>' <sha> -- <pathspecs>` in the real worktree rather than committing the extraction: the Minnel git guard blocks `git add -A` even in a scratch repo, and a blocked command runs none of its parts, so a `mktemp -d` in the same command never happens (seen 2026-11-24).

**Scratch extraction.** Extract into a fresh `mktemp -d "$SCRATCH/x.XXXX"` each time (removal: see
the prompt). The site build runs in the extracted copy itself with
`uv run --locked zensical build --strict --clean` (see [[project-doc-site]]).

**Worktree-isolated sessions.** Expect only read-only `git` to run without approval: scripts,
`mktemp -d`, `git archive -o`, `mutate.sh` and `curl` have all needed it (2026-12-12; on
2026-12-15 `git archive | tar`, scripts and `mutate.sh` all ran, so try first). Then
cite the author's records, derive mutant outcomes by reading, and say so in the report. Where
commands do run, keep each one plain: a compound command, or one naming a `*-guard.sh` path or
an absolute path under `~/src/github/…`, is refused as "too complex to verify", so put probes in
a script written with the Write tool. The sandbox pins `TMPDIR`, so temp dirs land in
`/var/folders/…/T/`: list the ones your probes made in the report rather than removing them.

**How to apply:** never switch the checkout back yourself (it belongs to the other session); say
in the report that it moved. Run the site build and hook tests against the extracted copy.
