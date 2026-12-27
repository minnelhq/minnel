---
name: project-ci-required-checks
description: The main branch's ruleset requires three checks by name, so a renamed CI job blocks merges and a new matrix job blocks nothing until it is added
metadata:
  type: project
---

On 2026-12-27 the ruleset on `main` required the checks `guards (gawk)`, `guards (mawk)` and
`build`, by those exact names. Read it with
`gh api repos/minnelhq/minnel/rules/branches/main` (the branch-protection endpoint answers 404:
the rules live in a ruleset).

**Why:** the names come from the workflow's `name:` and its matrix values. A diff that renames a
job or a matrix value leaves a required check that never reports, and every pull request then
waits on it. A job the diff adds (the `guards (mawk, Ubuntu 24.04)` job, added that day) is not
required until the maintainer adds it, so its failure doesn't block a merge.

**How to apply:** any diff to `.github/workflows/`. Compare the job names the workflow will
produce with the ruleset's list, and say which new job isn't required. Changing the ruleset is
the maintainer's step, not the branch's. The last run's log (`gh run view ID --log`) gives the
image behind `ubuntu-latest`; see [[feedback-closed-pipe-review]].

A job that pins a tool's version (the third job's `expect`, 2026-12-27) is checked by
extracting the step's `run` text from the YAML and running it with `bash -e` in a container,
with the right, a wrong and an empty value. That shows the script, not the hosted image: say
the job is unproven until its first run, and ask for the step's log line before the merge.
An `ubuntu:24.04` container has no git or jq, and installing gawk there makes it `awk`.
