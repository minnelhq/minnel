---
name: feedback-memory-folders-review
description: Probes for plugin/scripts/memory-folders.sh and /minnel:vacuum — name resolution, long names, sibling transcripts, the index check, unpinned lines, and how to dry-run claude purge safely
metadata:
  type: feedback
---

`memory-folders.sh` lists every auto-memory folder under `~/.claude/projects` for
`/minnel:vacuum` (reviewed twice on 2026-12-23, branch feat/vacuum-skill). See
[[feedback-plugin-scripts-review]] for the other read-only scripts and
[[feedback-mutate-runner-review]] for the mutant rule.

- **`resolve` (path from the folder's name).** Its awk prints `REST/ENTRY`, and the reader takes
  an empty REST as a whole match. Probe any change with a name that ends in a dash, beside a
  folder that spells the name less its last dash (`-proj-a-` beside `/proj/a`; fixed in the
  second run by requiring some of the name to be left). A path that spells a *different* name
  is the dangerous kind: the purge command then lists another project's data.
- **Long names.** A path past 200 characters gets a name of its first 200, a dash and a
  six-character suffix (207 on the review machine), and the script matches such a folder's
  transcript by the start of its cwd. Two things follow, both open on 2026-12-23: the sibling
  loop (`for s in "$d"-*/`) never matches a long project's worktree or subfolder folders, which
  share the first 200 characters and not the suffix, so those sessions don't count as a change;
  and a transcript that began in a subfolder gives the subfolder as the project's path.
- **Sibling transcripts.** A sibling counts when its newest transcript began under the
  project's path and it holds no `memory/*.md`. Still open: a worktree kept outside the
  project's folder isn't seen (the skill now says so). No worktree-named folder on the review
  machine held notes of its own.
- **Index check (`named`).** A note counts as named after a character outside
  `[A-Za-z0-9_.-]`. The cases pinned lower-case letters and the dot only; `_`, `-`, digits and
  capitals survived as mutants, as did `i > 1 &&` and the `- 1` (both near dead code).
- **Fixtures.** The `chmod 000` folder that pins the `ls -a` redirect needs its case guarded
  for root (simulate root with a no-op `chmod` first on PATH), and a suite stopped mid-block
  leaves it behind: `mutate.py`'s `rmtree(ignore_errors=True)` can't remove it.
- **Checking `claude purge` claims without touching real data:** seed
  `<tmp>/cfg/projects/<dashed path>/` with a note and a transcript and run
  `CLAUDE_CONFIG_DIR=<tmp>/cfg claude purge --dry-run <path>`. `claude purge` is the name since
  2.1.288 (`claude project purge` from 2.1.126; `claude project purge --help` still says so).
- **Running the script on the real folders** is read-only and took under 3 s; print only counts
  and the `project:` line kinds, never names or index lines, and delete the output afterwards.
  Run any loop over the folders under `sh` with `./*/`: the names start with a dash, and zsh
  prints each name when a glob has no match.
- **Closed pipes (2026-12-25).** The name-resolution reader and the 30-day check's reader
  must read every line: see [[feedback-closed-pipe-review]]. The fixture's four-path folder
  (`-e-f-g-h`) pins the first; the `-busy` folder of 2,000 recent transcripts pins the second
  (294d9eb; the mutant fails on macOS and on Ubuntu 26.04).
- **Skill grants.** `allowed-tools` lasts for the turn that ran the skill; the approval turn asks
  for each read and write. The author's headless runs record this, so check a changed step 5
  against those records rather than assuming the grant carries over.

**Why:** the script feeds a skill that names a `claude purge` command, so a wrong path or a wrong
"changed" answer points a deletion at a live project.
**How to apply:** any diff touching `plugin/scripts/memory-folders.sh`, its `guards.sh` block or
`plugin/skills/vacuum/SKILL.md`. Re-check the open gaps above first: they may be fixed.
