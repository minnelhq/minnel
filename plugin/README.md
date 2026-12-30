# Minnel

Minnel is a file-first operating model for Claude Code. Plans, decisions, the backlog and the
changelog live in files, so work survives compaction and a restart. This plugin packages the
methodology's artefacts so a project can adopt them without copying files by hand.

## What it ships

- Two subagents: `minnel:code-reviewer`, which reviews a branch's final diff before merge and
  reports findings without fixing them, and `minnel:test-writer`, which writes behaviour-driven
  tests.
- Three guard hooks: `bash-guard` (force push, `DROP TABLE`, skipping
  git hooks with `--no-verify`), `git-guard` (blanket staging, `git commit -a` included; by
  default it also asks before each push) and a test-directory guard, which keeps `test-writer`
  to test files, by folder or by name. They catch slips, not a determined command. A project can
  set what the bash and git guards do to allow, ask or block.
- A plan-recovery hook that names the active plan and its current stage at session start and
  after a compaction, so the work picks up where the plan says. A project with its own layout
  names its paths in `.claude/minnel.json`, which the hook, the skills and the agents follow.
- A check hook, off until a project sets `MINNEL_CHECK_COMMAND`: after each edit it runs that
  command, shows Claude a failure, and says when the check passes again.
- An update notice at startup when a newer release is out. `MINNEL_UPDATE_CHECK=off` turns it
  off.
- Ten skills: the rituals `/minnel:plan`, `/minnel:accept`, `/minnel:retro`, `/minnel:release`,
  `/minnel:wrap` and `/minnel:triage`; `/minnel:premerge`, which starts `minnel:code-reviewer` on
  the branch at a depth sized to the change; `/minnel:scaffold`, which asks for the project's
  conventions and writes the project files a plugin cannot ship, filled in with them;
  `/minnel:doctor`, which checks how the plugin is installed and wired for the project; and
  `/minnel:vacuum`, which sweeps Claude Code's auto memory across every project on the machine
  for notes saved in the wrong project and folders a finished project left behind.
  `/minnel:retro` proposes additions to the project's configuration and prunings of it, starting
  from `config-audit.sh`, a read-only script that lists each rule and memory file's length,
  Claude Code's auto memory included, and the paths they name that no longer exist.

## Install

The guards need `jq`. On Claude Code 2.1.292 or later, try Minnel in one repository first. Run this
in it:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope local
```

Then start a session there and run `/minnel:scaffold`. This install loads in that repository alone,
its worktrees included, and edits no tracked file. To use Minnel in every repository, install it at
user scope instead, and run the scaffold in each project that adopts it:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope user
```

Its guards then check every `Bash` command Claude runs, in every repository, and each `git push`
waits for your approval until a project changes that.
[Remove Minnel](https://minnelhq.github.io/minnel/plugin-guide/#remove-minnel) says how to move
from a trial to user scope, turn Minnel off or take it out.

Inside a session, `/plugin install minnel --marketplace minnelhq/minnel` works from 2.1.275. From
the shell before 2.1.292, add the marketplace first, and pass the same `--scope`:

```bash
claude plugin marketplace add minnelhq/minnel
claude plugin install minnel@minnel --scope local
```

To move to a later release, update the plugin and start a new session; with installs at more
than one scope, pass `--scope` (the plugin guide says which one a bare update picks). The update
refreshes the marketplace first.

```bash
claude plugin update minnel@minnel
```

When Minnel is synced to your claude.ai account, the desktop app runs that copy in place of the
install. Refresh it in claude.ai's plugin settings instead, then start a new session
([the plugin guide](https://minnelhq.github.io/minnel/plugin-guide/#install-this-plugin) says
more).

## More

- [The methodology](https://minnelhq.github.io/minnel/methodology/) explains
  what each piece is for.
- [Install this plugin](https://minnelhq.github.io/minnel/plugin-guide/#install-this-plugin)
  covers install scopes, updates, the scaffold's steps, the guards' settings and which pieces have
  had less use.
