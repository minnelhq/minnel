# Minnel

A file-first way of working with [Claude Code](https://code.claude.com/docs/en/overview), for
experienced solo developers.

Long Claude Code sessions lose things. Compaction, which summarises a long conversation to free
context, can drop the plan. A restart forgets what was decided, and a rule in `CLAUDE.md` holds
only while the model remembers it. Minnel answers with two habits. What must survive goes in
files: the plan, the decisions, the backlog and the changelog. What must hold is checked by hooks
and, before merge, by a review subagent. Hooks are scripts Claude Code runs at set points in a
session, such as before or after a tool call, so they don't depend on the model remembering. The
subagent is a separate AI assistant with its own context and instructions.

## Quick start

The guards need `jq`. On Claude Code 2.1.292 or later, try Minnel in one repository first. Run this
in it:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope local
```

Then start a session there and run `/minnel:scaffold`. It asks for the project's conventions, fills
in the project files with them, and reports what's left to fill, starting with the invariants.

This install loads in that repository alone, its worktrees included, and edits no tracked file. To
use Minnel in every repository, install it at user scope instead:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope user
```

Its guards then check every `Bash` command Claude runs, in every repository, and each `git push`
waits for your approval until a project changes that.
[Remove Minnel](docs/plugin-guide.md#remove-minnel) says how to move from a trial to user scope,
turn Minnel off or take it out. [Install this plugin](docs/plugin-guide.md#install-this-plugin)
covers older versions, install scopes and updates.

## What you get

- **Project files**, written by the scaffold: a lean `CLAUDE.md`, a Definition of Done,
  `docs/plans/`, `docs/backlog.md`, `docs/design/` and `CHANGELOG.md`, filled in with the
  conventions it asks you for. It skips any that exist, and can add a `docs/architecture.md`
  skeleton and install a `commit-msg` hook that checks the commit style.
- **Six rituals**. You start them, and Claude also runs `/minnel:accept` before it reports a stage
  done:
  - `/minnel:plan` explores read-only and proposes a plan;
  - `/minnel:accept` checks the diff against the Definition of Done;
  - `/minnel:wrap` closes a session with the records current;
  - `/minnel:retro` proposes configuration changes and prunings;
  - `/minnel:triage` reorders the backlog and shows the roadmap;
  - `/minnel:release` drafts changelog entries, then tags and publishes a merged release.
- **Three guards** that catch slips such as a force push, a skipped git hook or blanket
  staging. By default the git guard also asks before each `git push`. A project can set what
  the bash and git guards do to allow, ask or block.
- **A plan-recovery hook** that names the active plan and its current stage at session start
  and after a compaction. A project with its own layout names its paths in one file, which the
  hook, the rituals and the reviewer follow.
- **An optional check hook** that runs a quick command the project names after each edit,
  shows Claude a failure, and says when the check passes again: a point to commit at.
- **A doctor**, `/minnel:doctor`, that checks the install: the plugin's version at each scope and
  in the copy that runs, stale install entries, a competing reviewer, and the files and tools the
  rest relies on.
- **A memory sweep**, `/minnel:vacuum`, that looks across every project's auto memory on the
  machine: it finds notes saved in the wrong project, names the folders finished projects left
  behind, and changes nothing until you approve.
- **An update notice** at startup when a newer release is out, pointing to the doctor for the
  update command.
- **Two subagents**: `minnel:code-reviewer`, which reviews a branch before merge, and
  `minnel:test-writer`, which writes behaviour-driven tests. `/minnel:premerge` starts the review:
  it works out the range and depth, and says when to re-run it.

## Without the plugin

Every piece is also a drop-in file. Copy the [starter template](templates/CLAUDE.template.md)
into a project as `CLAUDE.md`, then adopt the [appendix artefacts](docs/appendices/README.md) one
at a time as they earn their place.

## Read more

- [The methodology](docs/methodology.md): what each piece is for, and why.
- [Field notes](docs/field-notes.md): Claude Code detail that changes with its version, dated.
- [Worked example](docs/worked-example.md): one real task traced end to end.
- [Plugin guide](docs/plugin-guide.md): installing, configuring, updating and removing the plugin.
- [Roll your own plugin](docs/roll-your-own-plugin.md): packaging your own setup, with Minnel's
  plugin as the example.

The same docs are on [the site](https://minnelhq.github.io/minnel/), with search. It follows
`main`, so it can show changes no release includes yet.

## Status

Minnel is maintained. It is pre-1.0 (see the [changelog](CHANGELOG.md)), so a minor release can
change how things work. I started it in June 2026 and run it on my own projects. It has had no
outside adopters or feedback yet, and it may be too rigid to suit everyone. If you try it,
[say how it went](https://github.com/minnelhq/minnel/issues/new?template=tried-minnel.yml),
whether you kept it or not. Other [issues](https://github.com/minnelhq/minnel/issues) are welcome
too.

## This repository

Minnel is developed with Minnel. The repo runs the plugin unchanged, with its own
[Definition of Done](.claude/rules/definition-of-done.md) and a
[consistency hook](.claude/hooks/docs-consistency.sh) tuned to a documentation project: a working
example of adapting the artefacts. [`CONTRIBUTING.md`](CONTRIBUTING.md) has the checks and the
site build.

## Licence

[Apache-2.0](LICENSE): use, modify and redistribute freely, including commercially. The licence
grants no rights to the project's name or marks (`LICENSE` §6) and carries an explicit patent
grant (§3).
