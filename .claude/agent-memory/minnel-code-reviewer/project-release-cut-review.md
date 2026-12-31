---
name: project-release-cut-review
description: What to check when reviewing a release cut — the release commit's shape, bump choice, changelog coverage, tags and GitHub Release notes
metadata:
  type: project
---

Split from [[project-plugin-minnel]] on 2026-12-02.

**Why:** a release cut is a small diff whose mistakes (a wrong bump, a stale heading, a tag on the
wrong commit) reach every installer.

**How to apply:**
- **Shape.** The release commit touches only `CHANGELOG.md`, `plugin.json`'s `version` and any
  backlog line the release skill's backlog step deletes, moves or re-tags, or that named the
  version's removed heading (0.28.0 reworded one, which the step doesn't mention).
  For a reordered cut, diff the `sort`ed lines. Release step 2 has the cut keep each shortened
  entry's category and clauses and check them against the doc; check it did. Diff each entry
  from the one its feat or fix commit wrote, not from the cut's parent: a shortening merged
  before the cut is invisible from there. After any rewrite, `grep -n '^## ' CHANGELOG.md` and
  check each release heading appears once and is well formed. A blank line plus an indented
  paragraph inside a list item makes the whole list loose on GitHub. Run record goes in
  the PR description; check the range it gives for the re-run includes its first commit. Contributor tooling
  (`mutate.sh`) left out on the maintainer's call; `network.hosts` is declaration-only, so
  leaving it out is fine. A body is
  optional: 0.5.0 and 0.6.0 had none, 0.7.0 and 0.7.1 explain a reorder or the bump choice; check
  any body's reason against the plugin diff since the last tag. The marketplace entry carries no
  version, and no other tracked file names the current one (`git grep -nE '0\.[0-9]+\.[0-9]+'`).
- **Category and bump.** 0.10.0 was clean: two `feat` commits made it minor, and a `feat` that
  alters existing behaviour (the reviewer's checks) sat under *Changed*, which is right: `/release`
  says a type only *suggests* the category. A `feat` touching only
  `.claude/hooks/docs-consistency.sh` is repo plumbing (no appendix embeds that hook, and it isn't
  in the plugin's `hooks.json`), so a patch is right even though `/release` maps `feat` to minor
  (0.7.1, the last-updated check).
- **Coverage.** Diff `--stat v<prev> <branch>` and map every non-internal file to an entry: repo
  `.claude/` changes that the README describes (the `close-plan` removal in 0.6.0) slip through,
  though 0.1.0 and 0.4.0 entries counted them. 0.9.1 was clean: its `v0.9.0..HEAD` stat had
  `.claude/rules/guard-changes.md`, `CLAUDE.md` and test-only `plugin/scripts/tests/` changes, all
  internal. Plugin DoD item applies (plugin.json touched). A plain `awk 'length>100'` over
  `CHANGELOG.md` flags old released lines (bytes, not characters); only the new section matters.
- **Backlog and private notes.** Check `docs/backlog.md` has no `### <version>` heading left for
  the version being cut (`/release` step 6), and for a renamed page that the built `site/` has the
  redirect stub at the old path. In a worktree the local-notes folder is a symlink, so
  `git check-ignore -q <folder>/x` fails ("beyond a symbolic link"); test the bare folder name.
- **Unreleased heading.** 0.5.0 to 0.7.0 renamed `## [Unreleased]` to the version; 0.7.1 onwards
  keep an empty one above (Keep a Changelog's and §8's form), which `/release` step 5 proposes
  since 0.8.0. Flag a cut that renames it. CHANGELOG has never had link reference definitions.
- **Tags and Releases.** Tags sit on the PR's *merge* commit, not the release commit (v0.5.0 = merge
  of #34, with fix commits after the cut). v0.6.0 is the first tag with a GitHub Release. Joining
  each entry onto one line in the notes file is a step in `/release` (Appendix M); check a release's
  notes against it: `gh api markdown -f mode=gfm` renders a soft break inside a list item as `<br>`
  (2026-11-24), and so does the release page (5 `<br>` in one wrapped v0.7.0 item, 0 after `gh
  release edit` with joined notes; 2026-11-25, the coordinator's report). `gh release create
  --verify-tag` aborts unless the tag is already on the remote, so a written procedure using it
  needs a tag push first (gh 2.105, 2026-11-24). Tagging prose must name the same commit everywhere:
  solo product discipline (§8), the release skill, the DoD and the changelog line. The GitHub repo
  is `minnelhq/minnel` for `gh api`. A "cut but not tagged" check must read the remote (`git
  ls-remote --tags origin`, `origin/main`), as sessions and git hygiene (§9) says, or a local
  unpushed tag hides it.
