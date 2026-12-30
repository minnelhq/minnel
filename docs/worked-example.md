# A worked example: making the doctor report the copy that runs

*Companion to "Minnel: a file-first operating model for Claude Code". Last updated 2026-12-30.*

---

This is one real task traced through the core loop (§2), with the artefacts it left behind. It
comes from Minnel's 0.15.0 release, so its subject is Minnel's own plugin, but its shape is
ordinary: a script reported the wrong thing, someone noticed by accident, and the fix went in with
tests and a review. Read it as a retrospective, not a tutorial.

## The task

`/minnel:doctor` checks how the plugin is installed: the version at each install scope, stale
entries, and whether the project's files are wired up. It reported every install at the latest
version while the session ran an older one.

The doctor never looked at the copy that was running. The Claude desktop app can install a plugin
from your claude.ai account, and when that copy and a local install share a name, the app runs the
account's copy. Updating the local install changes nothing the app runs, so the doctor said all
was well while the session ran stale code. Claude made the same mistake during the release: asked
which version the session ran, it read the local installs and answered wrongly.

## Found on the way

The bug wasn't on the [backlog](https://github.com/minnelhq/minnel/blob/main/docs/backlog.md) when
it surfaced. The [0.15.0
plan](https://github.com/minnelhq/minnel/blob/main/docs/plans/archive/release-0.15.0.md) was
testing something else, which copy Claude Code loads when two share a name, and its notes record
the bug as "not in scope, found on the way". The maintainer added it to the backlog under 0.15.0
and to the active plan as a new stage, and the plan's Deviations say so. Because the plan lives in
a file (§3), its scope can change mid-flight without anyone losing their place: the next session
reads the new stage from the file.

## Explore: test, don't assume

The Claude Code docs said a copy synced from claude.ai loses to a local one, and didn't name the
desktop app's sessions. So the plan tested it: in the CLI with throwaway plugins, each with a
startup hook that printed a marker, and in the desktop app from its log:

- In the CLI, of two enabled installs with one name, the one listed first in the settings ran.
- In the CLI, a copy passed with `--plugin-dir` ran in place of the installed one.
- In the desktop app, the log read `exists in both remote and local. Using remote.`: the synced
  copy won, the reverse of what the docs led one to expect.

Each result went into the plan with the Claude Code and app versions it was seen on. The results
now sit in [the plugin guide](plugin-guide.md#when-the-wrong-version-loads).

## Plan: the question that shaped it

How can a script tell which copy is running? Nothing Claude Code lists says which copy the desktop
app chose: the CLI listed the synced copy as disabled while the app ran it. But the doctor's
script ships inside the plugin, so the copy running it *is* the copy that runs: it can read its
own manifest. The stage's steps followed from that. Report the running copy's version, warn when
no install has it, and name the likely cause and its fix. Its acceptance criteria said what done
would look like: the plugin's test suites pass, and a live run in the CLI and in the desktop app
is recorded with versions.

## Execute

The change ([b935999](https://github.com/minnelhq/minnel/commit/b935999)) reads the version from
the plugin's own `plugin.json`:

```sh
RUNNING=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' \
  "$PLUGIN_ROOT/.claude-plugin/plugin.json" 2>/dev/null | head -n 1)
```

It compares that with the installs that decide what loads for the project, and a mismatch is a
warning that says what to do:

```
WARN  running copy: minnel 0.11.0, from …, but the installs above are at 0.12.0. In the
      desktop app a copy synced from your claude.ai account runs in place of local installs:
      refresh it in claude.ai's plugin settings, then start a new session. …
```

Ten test cases pin the behaviour: a match, a mismatch, two installs at different versions, another
project's install that shouldn't count, and more. This repository's Definition of Done also asks
that each new behaviour have a test that fails when it is removed. So each new line was broken in
turn with the repository's mutation script, every one was caught, and the plan lists them. Live
runs in the CLI and the desktop app showed the output where the user sees it.

## Review and Accept

Then the `code-reviewer` subagent (§4) read the branch's final diff (§7). On the whole 0.15.0
branch it found nothing Critical, four Warnings and four suggestions; two of them touched this
change. One suggestion was a missing test: no case put a synced copy in the install list, and a
broken version of the filter that decides which installs count survived the suite. The case was
added, and it now catches that break. One Warning was about evidence, not code: the plan recorded
the test runs without the commit they ran on, so the reviewer had to run the suites again before
trusting them. The plan now names the commit for each run, which lets a reviewer cite the record
instead.

The fixes got one re-run of the reviewer, which confirmed all eight. Each Definition of Done item
was checked against its evidence before the stage was called done, and the branch merged as
[#70](https://github.com/minnelhq/minnel/pull/70).

## Wrap and retro

The plan was closed and archived with the release. `/wrap` (Appendix N) then recorded the
session's corrections in it ([#72](https://github.com/minnelhq/minnel/pull/72)), without proposing
fixes on the spot. There were two:

- Asked which version the session ran, Claude read the local installs, not the synced copy.
- After the release, Claude said a bare `claude plugin update` would update the user-scope
  install. Inside the project it updated the project-scope one, which cost two extra runs.

The retro (§8) read them and turned each into a fix
([#73](https://github.com/minnelhq/minnel/pull/73)). The doctor's description says to run it when
asked which version runs, so the answer comes from the check rather than from memory. The plugin
doc says which install a bare update picks. And this repository's Definition of Done asks for a
doctor run once a release is tagged, passing on the fix each version warning names.

That is the whole rhythm. Explore by testing, plan from what the tests showed, make the small
change with tests that fail when it breaks, let the reviewer find what you missed, accept against
an explicit bar, and fold each correction back into the tools.
