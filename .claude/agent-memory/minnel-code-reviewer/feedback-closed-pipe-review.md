---
name: feedback-closed-pipe-review
description: Probing a plugin script for writes to a pipe whose reader left (SIGPIPE ignored on CI) — messages by tool, readers that drain, fixture sizes, a Linux container recipe matched to CI's image
metadata:
  type: feedback
---

`.claude/rules/plugin-scripts.md` has the rule since 2026-12-26 (a pipe's reader reads to the
end) and why: a runner ignores SIGPIPE, so a writer whose reader left early (`head -1`,
`grep -q`, `sed 1q`, an awk `exit`) prints on standard error there, by a race. This note keeps
the probes. Claude Code's Bash tool on the review machine leaves SIGPIPE at its default
(`yes | head -1` gave 141 on 2026-12-25); `all-awks.sh` ignores it from the same date as the
rule, and a suite run by itself or under `mutate.sh` doesn't. First seen in `memory-folders.sh`,
then in `config-audit.sh`'s `in_repo` (fix/vacuum-closed-pipe, 2026-12-26); see
[[feedback-memory-folders-review]] and [[feedback-config-audit-review]].

- **What each writer prints.** dash `printf: I/O error`; bash `printf: write error: Broken pipe`;
  GNU find `find: 'standard output': Broken pipe`; BSD find (macOS 27.2) `find: stdout:
  Undefined error: 0`. A writer with `2>/dev/null` (the script's `ls -t`) stays quiet.
- **Readers that look early but drain (checked 2026-12-26).** GNU grep 3.11 and 3.12 with
  standard output on `/dev/null` read a piped input to its end (`yes | grep -c y >/dev/null` ran
  until stopped; `grep -q` left at once). A script can't count on that: `in_repo` used
  `grep -cF … >/dev/null` for one commit (ba1558c) and has read the list with an awk that has
  no `exit` since 613d09f. mawk (20260129 on Linux, 20260302 on macOS) reads the whole pipe before
  an `exit` takes effect, so a mutant that adds `exit` to an awk reader survives under mawk and
  is caught under gawk and BSD awk: ask which awk a "caught" record ran under.
- **Probe.** `(trap '' PIPE; sh SCRIPT ARGS) 2>&1 >/dev/null`, under dash and bash, 20 or more
  runs, with a fixture large enough for the writer to still be writing when the reader goes.
  A shell `printf` failed with a second line to print; find needed far more: 2,000 long-named
  files failed every run on both systems, and 5 KB never failed on Linux. Never `export` the
  list to the tested shell: Linux caps one environment string at 128 KB, every exec then fails
  with "Argument list too long", and the probe reads "0 of 20". Have the shell `cat` a file.
- **Re-run the author's tool probes.** The author recorded "BSD find is silent" from a probe of
  3,000 files; the same probe here printed the error 29 of 30 times. My own guess that GNU grep
  stops at the first match with `>/dev/null` was wrong too. A reason that rests on how a tool
  behaves needs the probe, on the system the reason is about.
- **Old script against new tests.** Copy only the old script into a copy of the new tree. An
  archive of the old commit carries the old tests.
- **Linux without CI.** Read the image from the last CI log first (`gh run view ID --log`, the
  `Image:` line and the awk version): on 2026-12-25 it was ubuntu-26.04 with mawk 1.3.4
  20260129. `podman machine start`, then
  `tar -C DIR -c . | podman run -i --rm --sig-proxy=false docker.io/library/ubuntu:26.04 bash -c
  'mkdir /w && tar -x -C /w; apt-get update -q; apt-get install -y -q git jq gawk mawk python3;
  useradd -m rev; chown -R rev /w; su rev -c "bash /w/probe.sh"'`, with `run_in_background`.
  apt had network on 2026-12-26 and none the day before. Ubuntu 24.04's older mawk behaves
  differently ([[feedback-index-measure-review]]); CI gained a job for it on 2026-12-27
  ([[project-ci-required-checks]]). As root one `memory-folders.sh` case doesn't print, so
  `guards.sh` gives one `ok` line fewer than unprivileged: `podman exec --user 12345:12345 -e
  HOME=DIR -e TMPDIR=DIR` runs unprivileged without adding a user. Afterwards `podman rmi` the
  images and `podman machine stop`, unless the caller's container is in use.
- **Scope of a search.** `plugin/scripts/*.sh` leaves out the scaffold's `commit-msg` template
  and the repository's consistency hook. Their early readers take a subject line or a short
  list, never more than a pipe holds (checked 2026-12-26).

**Why:** the suites pass locally and on a pull request, then fail on the push to main, so the
defect reaches main before anyone sees it.
**How to apply:** any diff to a plugin script or hook that adds or keeps a pipe into a reader
that can stop early, and any mutant-list reason that rests on how a tool behaves.
