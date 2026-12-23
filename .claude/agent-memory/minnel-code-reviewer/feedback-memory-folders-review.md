---
name: feedback-memory-folders-review
description: Probes for plugin/scripts/memory-folders.sh and /minnel:vacuum — name resolution, sibling transcripts, unpinned lines, and how to dry-run claude purge safely
metadata:
  type: feedback
---

`memory-folders.sh` lists every auto-memory folder under `~/.claude/projects` for
`/minnel:vacuum` (first reviewed 2026-12-23, branch feat/vacuum-skill). See
[[feedback-plugin-scripts-review]] for the other read-only scripts and
[[feedback-mutate-runner-review]] for the mutant rule.

- **`resolve` (path from the folder's name).** Its awk prints `REST/ENTRY`, and the reader takes
  an empty REST as a whole match. A prefix match that uses up the name's last dash also left REST
  empty, so `-proj-a-` (the folder of `/proj/a_`) resolved to `/proj/a`. Probe any change with a
  name that ends in a dash, beside a folder that spells the name less its last dash, with the
  real folder present and gone. Two paths spelling one name (`a-b`, `a/b`) is harmless for
  `claude purge`, which names the same folder for both; a path that spells a *different* name is
  not, since the purge command then lists another project's data.
- **Sibling transcripts (`for s in "$d"-*/`).** Counts a folder whose name starts with the
  project's and whose newest transcript began under its path. Two gaps on 2026-12-23: a nested
  project with notes of its own counts for its parent (two parent folders on the review machine
  had 129 and 145 such siblings, 12 and 15 with notes), and a worktree made outside the project
  folder (`git worktree add ../x`) shares the memory but isn't counted. `claude purge` itself
  warns about transcripts of worktrees outside the project folder.
- **Lines no case pinned (2026-12-23):** the `30` in `-mtime -30`, `PPATH=${res#* }` (a
  transcript path with a space; `##` survived), the quotes round `"$PPATH"` in the case pattern.
  The author's four survivors (`head -1`, `LC_ALL=C`, the `ls -a` redirect, the `/` default) had
  sound reasons, though a `chmod 000` folder under the test root would pin the redirect for a
  non-root run.
- **Index matching** is `grep -F` on the bare file name, so `one.md` reads as named when the
  index names `phone.md`.
- **Checking `claude purge` claims without touching real data:** seed
  `<tmp>/cfg/projects/<dashed path>/` with a note and a transcript and run
  `CLAUDE_CONFIG_DIR=<tmp>/cfg claude purge --dry-run <path>`. On 2.1.355 it listed the folder for
  a path that no longer exists, and deleted nothing. `claude purge` is the name since 2.1.288
  (`claude project purge` from 2.1.126).
- **Running the script on the real folders** is read-only and took under 3 s; print only counts
  and the `project:` line kinds, never names or index lines, and delete the output afterwards.
- **Skill grants.** `allowed-tools` lasts for the turn that ran the skill; the approval turn asks
  for each read and write. The author's headless runs record this, so check a changed step 5
  against those records rather than assuming the grant carries over.

**Why:** the script feeds a skill that names a `claude purge` command, so a wrong path or a wrong
"changed" answer points a deletion at a live project.
**How to apply:** any diff touching `plugin/scripts/memory-folders.sh`, its `guards.sh` block or
`plugin/skills/vacuum/SKILL.md`. Re-check the gaps above first: they may be fixed.
