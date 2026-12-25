---
name: feedback-closed-pipe-review
description: Probing a plugin script for writes to a pipe whose reader left (SIGPIPE ignored on CI) — messages by tool, fixture sizes, a Linux container recipe, the open config-audit.sh case
metadata:
  type: feedback
---

A GitHub Actions runner starts every step with SIGPIPE ignored; Claude Code's Bash tool on the
review machine leaves it at its default (`yes | head -1` gave 141 on 2026-12-25). So a pipe
whose reader leaves early (`head -1`, `grep -q`, `sed 1q`, an awk `exit`) is silent locally and
prints on standard error on CI, by a race. First seen in `memory-folders.sh`
(fix/vacuum-closed-pipe, 2026-12-25); see [[feedback-memory-folders-review]] and [[feedback-plugin-scripts-review]].

- **What each writer prints.** dash `printf: I/O error`; bash `printf: write error: Broken pipe`;
  GNU find 4.9 `find: 'standard output': Broken pipe` and `find: write error`; BSD find (macOS
  27.2) `find: stdout: Undefined error: 0`. A writer with `2>/dev/null` (the script's `ls -t`)
  stays quiet.
- **Probe.** `(trap '' PIPE; sh SCRIPT ARGS) 2>&1 >/dev/null`, under dash and bash, 20 or more
  runs, with a fixture large enough for the writer to still be writing when the reader goes.
  A shell `printf` failed with a second line to print; find needed far more: 2,000 long-named
  files failed every run on both systems, 41 KB of paths failed 29 of 30 on macOS, and 5 KB
  never failed on Linux.
- **Re-run the author's tool probes.** The author recorded "BSD find is silent" from a probe of
  3,000 files and gave it as the reason a mutant survived; the same probe here printed the error
  29 of 30 times. A survivor explained by "this tool can't fail here" needs the probe repeated
  with a bigger input before the reason is accepted.
- **Old script against new tests.** Copy only the old script into a copy of the new tree. An
  archive of the old commit carries the old tests, and "the new case did not fail" then means
  nothing (I made that mistake once in the Linux probe).
- **Linux without CI.** `podman machine start`, then pipe the trees in:
  `tar -C DIR -c . | podman run -i --rm --sig-proxy=false docker.io/library/ubuntu:24.04 bash -c
  'mkdir /w && tar -x -C /w; useradd -m rev; chown -R rev /w; su rev -c "bash /w/probe.sh"'`.
  Start it with `run_in_background` or keep it under three minutes: a foreground run moved to
  the background was stopped (state T) through podman's signal proxy. apt had no network, and
  the memory-folders cases needed neither git nor jq. Afterwards `podman rmi` the image and
  `podman machine stop`: the machine was stopped when the review began.
- **Open on 2026-12-25:** `config-audit.sh`'s `in_repo` pipes the whole file list from a shell
  `printf` into `grep -qF` or an awk that exits. In a repository of 4,000 files it printed the
  I/O error in 20 of 20 runs under dash and bash with SIGPIPE ignored; this repository's 152
  files never did. Grep `plugin/scripts/*.sh` for `| grep -q`, `| head` and awk `exit` on any
  branch that touches them.

**Why:** the suites pass locally and on a pull request, then fail on the push to main, so the
defect reaches main before anyone sees it.
**How to apply:** any diff to a plugin script or hook that adds or keeps a pipe into a reader
that can stop early, and any mutant-list reason that rests on how a tool behaves.
