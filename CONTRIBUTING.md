# Contributing

Minnel is mostly Markdown: the methodology under `docs/` and the starter templates under
`templates/`. The plugin under `plugin/` adds shell scripts with their own tests. None of it needs a
build.

## Conventions

[`CLAUDE.md`](CLAUDE.md) sets the project's conventions: British English, ISO dates, Conventional
Commits and a changelog entry for each user-facing change. Prose follows the
[house voice](.claude/rules/house-voice.md). The
[Definition of Done](.claude/rules/definition-of-done.md) lists what a change must clear before it
merges, and which checks apply to it. To add, remove or rename a methodology section or appendix,
use the [`add-section`](.claude/skills/add-section/SKILL.md) skill, which updates the
cross-references and counts that depend on it.

## How this repository uses Minnel

[`.claude/settings.json`](.claude/settings.json) installs the Minnel plugin from GitHub's `main`,
so its rituals, guards and `minnel:code-reviewer` run here as they would for an adopter. A merged
edit to `plugin/` reaches this repo only after a release raises the plugin's version and the
install is updated. To try an edit before then, start Claude Code with
`claude --plugin-dir ./plugin`. That copy replaces the installed `minnel@minnel` for the session,
hooks and skills alike.

When Minnel is synced to your claude.ai account, the desktop app loads that copy in place of any
local install of the same name. The
[plugin guide](docs/plugin.md#when-the-wrong-version-loads) says how each app chooses. For a
live run there, copy `plugin/` to a scratch folder and change the `name` in its
`.claude-plugin/plugin.json` (to `minnel-dev`, say). Install it from a scratch marketplace: a
folder whose `.claude-plugin/marketplace.json` lists the copy under a marketplace name other than
`minnel`, added with `claude plugin marketplace add <folder>`, then
`claude plugin install minnel-dev@<marketplace name>`. It loads beside the synced copy, with its
skills under the new name, and both copies' hooks run: each `Bash` call meets both sets of
guards. Remove the install, marketplace and folder afterwards.

The Markdown has no build or test step. The `PostToolUse`
[consistency hook](.claude/hooks/docs-consistency.sh), a script Claude Code runs after each edit,
flags US spellings, full dates not in ISO `YYYY-MM-DD`, broken intra-repo links, and dangling §
cross-references and appendix letters (A–R). It also flags a stale "Last updated" line, an
appendix that has drifted from the plugin file it ships as, a line over 100 columns in a
hard-wrapped file such as this one or `CHANGELOG.md`, and a `docs/` path that git ignores, so
private notes stay unnamed. It flags a section number used as a noun too (`§10 says`), where the
house rule names the section first and gives its number after it in parentheses. Review covers
the rest.

The hook sees only edits Claude Code makes with its edit tools. To check every file a branch
changed, however it was edited, run it yourself:

```sh
.claude/hooks/docs-consistency.sh --changed origin/main
```

It lists the checks each file got, or says that none covers it, and exits 1 when it finds
something. The hook has its own tests, which need `git` and `jq`:

```sh
.claude/hooks/tests/docs-consistency.sh
```

## Checks

Before merging a change to `plugin/` or `.claude-plugin/`, run the guard and `commit-msg` hook
tests and both plugin validations:

```sh
plugin/scripts/tests/all-awks.sh
```

`all-awks.sh` runs the suites with SIGPIPE ignored, as every step on a GitHub Actions runner does.
A script that writes to a pipe whose reader has left then prints an error here, as it would on CI.

CI also runs the suites under the older mawk of Ubuntu 24.04 (1.3.4 20240123). To reproduce a
failure there, run `all-awks.sh` in an `ubuntu:24.04` container with git, jq and python3 installed.
Its `mawk` is that version, and is `awk` unless gawk is installed too.

```sh
claude plugin validate plugin
```

```sh
claude plugin validate .
```

When a script gains a behaviour, check that a case notices its removal. The mutation runner
replaces a fixed string in a copy of the plugin and runs the suite on the copy; "survived" means no
case failed. It takes a file under `plugin/`, or `.claude/hooks/docs-consistency.sh`, which it runs
through that hook's own suite. List the mutants and their results, with a one-line reason for each
survivor you keep, in the plan's Deviations, or in the PR description when there is no plan:

```sh
plugin/scripts/tests/mutate.sh scripts/check-hook.sh 'command -v jq >/dev/null 2>&1 || exit 0' ''
```

Before the review, and after each fix to a script, sweep the lines the branch added. With
`--added` and a commit, the runner takes each line the script has gained since that commit and
makes one change at a time: the line deleted, then each change inside it. Those drop or loosen a
`case` pattern, change a regular expression's anchor, last class, `[:space:]` or `+`, and delete
a statement that shares its line with others. It prints "survived" for a change no case noticed:

```sh
plugin/scripts/tests/mutate.sh --added "$(git merge-base origin/main HEAD)" scripts/check-hook.sh
```

Give each survivor a case or a reason, in the same list; one reason may cover several. A deleted
line that is caught may only have broken the script, and the sweep changes no comparison and moves
no condition, so it adds to the mutants you choose and doesn't replace them. Where a deletion
leaves a script its shell can't parse, `:` takes the line's place if that parses, marked "(as :)".
Otherwise the deletion runs marked "(no longer parses)", as does a change inside the line that
breaks the script, or either one that breaks an awk program: a catch there shows only that a case
reads as far as the line.

The runner needs Python 3.11 or later. A mutant of a `scripts/*.sh` file runs only that script's
`guards.sh` cases; any other file runs a whole suite. A suite stops at its first failure. Mutants
run in parallel, one per CPU unless `MINNEL_MUTATE_JOBS` says otherwise. A mutant whose suite runs
past `MINNEL_MUTATE_TIMEOUT` seconds is stopped and fails the run: re-run it with
`MINNEL_MUTATE_JOBS=1`, and list one that still times out as caught (timeout), since it makes a
script hang. To run one script's cases by hand, name it in `MINNEL_GUARDS_ONLY`:

```sh
MINNEL_GUARDS_ONLY=check-hook.sh plugin/scripts/tests/guards.sh
```

Before merging a change to a published doc, `mkdocs.yml`, `pyproject.toml`, `uv.lock` or
`.github/workflows/docs.yml`, build the site strictly, as CI does (see below for the setup):

```sh
uv run zensical build --strict
```

## Building the site locally

The site is built with [Zensical](https://zensical.org/), pinned in `pyproject.toml` and locked
in `uv.lock`. It needs [uv](https://docs.astral.sh/uv/) 0.13.13 or later, which fetches Python
3.11 or later if none is installed; CI builds on 3.15. Set it up once, then serve the site at
<http://localhost:8000>:

```sh
uv sync
```

```sh
uv run zensical serve
```

To move to a newer Zensical, run `uv lock --upgrade-package zensical`, then the strict build.
That stays within the `~=0.1.3` pin; a 0.2 release needs the pin in `pyproject.toml` raised first.

`zensical serve` only warns about a broken link, so run the strict build above before opening a
pull request. The decision records explain the setup:
[0002](docs/design/0002-publish-as-doc-site.md) on publishing a site at all,
[0003](docs/design/0003-build-site-with-zensical.md) on Zensical,
[0005](docs/design/0005-deploy-the-site-on-push.md) on deploying from `main` and
[0006](docs/design/0006-self-host-mermaid.md) on the pinned mermaid.js.
