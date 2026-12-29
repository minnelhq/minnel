# Minnel as a plugin

*Companion to "Minnel: a file-first operating model for Claude Code". Last updated 2026-12-30.*

---

## Why this is the endpoint, not an extra

Everything the methodology builds lives scattered across a project's `.claude/` directory and `settings.json`: the `code-reviewer` and `test-writer` subagents, the git and format hooks, the `.claude/rules/` Definition of Done, the ritual commands (`/plan`, `/accept`, `/retro`, `/release`, `/wrap`, `/triage`) and the skills. That works for one repo. The moment you want the same setup in a second project, you are copy-pasting, and the copies drift.

A **plugin** is the smallest unit of distribution for a Claude Code setup: one directory that bundles agents, skills, hooks, and MCP wiring, with a small manifest, installable into any project in one step. So the practical payoff is that your operating model stops being per-project scaffolding and becomes one versioned thing you drop in anywhere.

The strategic payoff matters more, and it is the reason to treat this as the natural conclusion of the whole exercise. A methodology aimed at experienced engineers travels further as an *installable, opinionated harness* ("here is my Claude Code operating model, `plugin install` it") than as a document of principles. For a methodology meant for others, the plugin is what people adopt and the document explains why.

> **Versioning note.** Plugin mechanics move quickly. What follows was checked on 2026-11-23 against the official plugin docs (which cite Claude Code up to v2.1.330) and run on v2.1.273. The one-step install, which needs v2.1.292, was checked against `claude plugin install --help` on v2.1.330. Confirm the manifest schema and directory conventions against the plugins reference before relying on them, and update Claude Code if `claude plugin` is not recognised.

---

## Install this plugin

This repository ships the methodology as a plugin in `plugin/`, listed by a marketplace at the repository root. From a terminal, on Claude Code 2.1.292 or later, try it in one repository first. Run this in it:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope local
```

To use Minnel in every repository, install it at user scope instead:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope user
```

This adds the marketplace to your user settings if you haven't added it yet, then installs the plugin. Inside a session, `/plugin install minnel --marketplace minnelhq/minnel` does the same from 2.1.275, after asking you to confirm the marketplace. From the shell before 2.1.292, add the marketplace first:

```bash
claude plugin marketplace add minnelhq/minnel
claude plugin install minnel@minnel --scope local
```

The scope decides where Minnel loads and which file records it:

| Scope | Loads in | Recorded in |
|---|---|---|
| `local` | this repository, its subfolders and worktrees included, for you alone | `.claude/settings.local.json` |
| `project` | sessions started in the folder you installed it in, and in the same folder of a worktree once you commit the file | `.claude/settings.json`, for everyone who works on the project |
| `user`, the default | every repository on this machine | `~/.claude/settings.json` |

Every scope brings the guards: they check each `Bash` command Claude runs, and by default `git push` waits for your approval. At user scope that holds in repositories that never adopted Minnel too. Outside a git repository, a local-scope install loads only in sessions started in the folder you installed it in. Claude Code doesn't add `.claude/settings.local.json` to `.gitignore` when it installs a plugin, so add it yourself if `git status` lists it. The one-step form adds the marketplace to your user settings at any scope; `claude plugin marketplace add` takes its own `--scope`. Where Minnel loads was tested on Claude Code 2.1.358 (2026-12-30) in the CLI, with a scratch plugin. Inside a session, `/plugin` opens the same catalogue.

To move to a later release, update the plugin:

```bash
claude plugin update minnel@minnel
```

The command refreshes the marketplace before it looks for a new version; `claude plugin marketplace update minnel` refreshes only the catalogue and leaves the install where it is. Installs don't move by themselves, because auto-update is off by default for a third-party marketplace. You can turn it on in `/plugin`'s Marketplaces tab. Either way, Minnel says at startup when a newer release is out (below). Without `--scope`, the update picks the most specific scope Minnel is installed at for the current project: local, then project, then user (from Claude Code 2.1.281). Pass `--scope user` to update the user-scope install as well. The new version loads in your next session, or after `/reload-plugins`. An install moves only when a release raises the plugin's version. `CHANGELOG.md` says what each release changed. When Minnel is synced to your claude.ai account, the desktop app runs that copy in place of the install; refresh it in claude.ai's plugin settings instead (below).

Then, in each project that adopts it:

1. Run `/minnel:scaffold`. A plugin cannot ship project files, so this writes them: `CLAUDE.md`, the Definition of Done rule, `docs/plans/`, `docs/backlog.md`, `docs/design/` and `CHANGELOG.md`, and `docs/architecture.md` if you ask for it. First it reads what the project shows (its manifests' commands, `git log`, an existing changelog, a gitignored notes folder) and asks you in one message for its conventions, each with a proposed answer. The questions cover the commands, language and dates, commit style, changelog format, private notes, where the active-plan pointer lives, the review gate and the model the reviewer runs on, each guard's setting, the check hook's command, the Appendix Q `commit-msg` hook and whether to write an architecture document. It fills the files with your answers, writes any guard you change and the check command under `env` in `.claude/settings.json`, and installs the hook if you ask for it. It skips any file that already exists, and each write under `.claude/` asks for your approval. If you decline the architecture document, it leaves the pointers to it out of the `CLAUDE.md` it writes; if the project already keeps one elsewhere, it points them there. If the project keeps its working agreement in `.claude/rules/working-agreement.md`, the scaffold leaves the Working agreement section out of `CLAUDE.md` and skips the review-gate question, the reviewer's model included; add the model line to that file yourself if you want one.
2. Fill in the placeholders it reports. The invariants in `CLAUDE.md` come first: the scaffold can't know them.
3. Use the rituals as the methodology's skills and commands section (§10) describes: `/minnel:plan`, `/minnel:accept`, `/minnel:retro`, `/minnel:release`, `/minnel:wrap` and `/minnel:triage`.
4. Before merging a branch, run `/minnel:premerge`, or let Claude run it: it starts `minnel:code-reviewer` on the branch (below).
5. After installing or updating, run `/minnel:doctor` to check the install (below).

In a git worktree of a project that installs Minnel at project scope, sessions load the main checkout's version. The exception is a desktop-app worktree session when Minnel is also installed at user scope: it loads the user-scope version, which `--scope user` updates. With a user-scope install, a worktree's first session also writes a project-scope entry under the worktree's path, at the user-scope version. That entry decides nothing. Run in a worktree, `/minnel:doctor` checks the main checkout's entry and says the worktree's own one decides nothing. Tested on Claude Code 2.1.332 (2026-12-02) in CLI and desktop-app worktrees. A copy synced from your claude.ai account overrides all of this in the desktop app, as described below.

`claude plugin update minnel@minnel --scope project` moves one project-scope entry of the repository: the first that `claude plugin list --json` lists whose folder still exists, whichever checkout or subfolder you run it in. When a worktree's entry, or another project's in the same repository, is listed before yours, the update moves that one, and a second run says Minnel is already at the latest version. `/minnel:doctor` then names the entry in front and gives a command that reinstalls Minnel in your project's folder and leaves the other entry alone:

```bash
claude plugin marketplace update minnel && claude plugin uninstall minnel@minnel --scope project --keep-data && claude plugin install minnel@minnel --scope project
```

The other entry stays first, so the warning can return with the next release, with the same fix. Claude Code may rewrite the project's `.claude/settings.json` on the way, with its keys in another order and the same content. Tested on Claude Code 2.1.358 (2026-12-29) in the CLI, with a scratch plugin.

At local scope, one entry sets the version for the whole repository, its worktrees and subfolders included: the first local-scope one that `claude plugin list --json` lists for it, even when that entry's folder has been deleted. `claude plugin update minnel@minnel --scope local` moves that entry from anywhere in the repository, so no reinstall is needed. `/minnel:doctor` checks that entry alone and names its folder when it isn't yours. A local-scope entry also wins over a user-scope install. Tested on Claude Code 2.1.358 (2026-12-30) in the CLI, with a scratch plugin.

When two copies of a plugin share a name, only one loads, and the CLI and the desktop app choose differently. In the CLI, a copy passed with `--plugin-dir` replaces any installed one for that session. Of two installs from different marketplaces enabled in the same settings file, the one listed first in its `enabledPlugins` loads, though `claude plugin list` shows both as enabled. A copy synced from your claude.ai account loses to a local install. The desktop app does the reverse: when Minnel is synced to your account from claude.ai's plugin settings, the app loads that copy in place of every local install. `claude plugin update` then changes nothing the app runs; refresh the synced copy in claude.ai's plugin settings, and the app fetches it at its next session start. On macOS the app's log (`~/Library/Logs/Claude/main.log`) names the copy it chose: `exists in both remote and local. Using remote.` means the synced one. Tested on Claude Code 2.1.334 in the CLI and desktop app 18.19841.1 (2026-12-02).

Claude runs `/minnel:accept` itself before it reports a stage or change done (§10). The other rituals and `/minnel:scaffold` are user-only skills: each sets `disable-model-invocation: true`, so Claude never starts one by itself. A message that asks for one in words ("run triage") doesn't start it, and Claude may run another installed skill whose description matches instead. To have Claude run one as part of a request, name it in full after some other text, as a separate word with no punctuation attached: "run /minnel:triage", or "check the branch, then /minnel:retro". The [Claude Code skills docs](https://code.claude.com/docs/en/skills) count a skill named this way as your permission for that message. Claude can run it while it responds, if your wording asks for it. A message that starts with the name runs the skill straight away. Tested on Claude Code 2.1.330, in the CLI (2026-11-25) and the desktop app (2026-11-24).

The `skillOverrides` setting, which changes whether Claude sees a skill, doesn't apply to plugin skills. If you want Claude to start a ritual unprompted, when a task looks like one, there are two routes:

- Copy the skill's folder into `.claude/skills/` and delete the `disable-model-invocation` line from its `SKILL.md`. The copy loads beside the plugin's, as `/triage` next to `/minnel:triage`. Give a copy of `plan` another name, because a project skill named `plan` replaces the built-in `/plan` in a terminal session. A copy of `retro` also needs the plugin's `scripts/config-audit.sh`: put the script in the copied folder, and change `${CLAUDE_PLUGIN_ROOT}/scripts/` to `${CLAUDE_SKILL_DIR}/` in both places the `SKILL.md` names it. A copy of `vacuum` needs `scripts/memory-folders.sh` the same way. The copy doesn't change when the plugin updates, so compare it with each release.
- Fork the plugin, remove the key from the skills you want, and install the fork in place of Minnel. You then merge each upstream release yourself.

The plugin keeps the key on seven of its ten skills: the methodology's skills and commands section (§10) asks it of every ritual except `/minnel:accept`, the scaffold writes project files, and `/minnel:vacuum` moves notes between projects' memory folders. `/minnel:doctor`, like `/minnel:accept`, only reports, and `/minnel:premerge` changes no file except the record of the run in the active plan, and the working agreement asks Claude to run it before a merge. A project copy can loosen a skill but can't tighten one, because the plugin's version still loads beside it.

What else is active once installed:

- The `code-reviewer` and `test-writer` subagents, listed as `minnel:code-reviewer` and `minnel:test-writer`. `minnel:code-reviewer` is the pre-merge review the working agreement asks for, and `/minnel:premerge` starts it on the branch at a depth sized to the change: it checks the branch against the Definition of Done and the project's invariants, and keeps what it learns in its memory. Claude Code's built-in `/code-review` (alias `/review`) is another tool. It hunts for bugs in the current diff, a branch, a pull request or a revision range, at a level you pick, and can apply its fixes. Run it for a second look at the code whenever you like, but a `/code-review` run is not the pre-merge review. For a thorough review, the kind a hook, guard or script gets, `/minnel:premerge` runs `/code-review high` on the review's range first, then has the reviewer confirm, reject or re-rate its findings beside the Definition of Done. In a trial on two merged branches (Claude Code 2.1.346, 2026-12-15), that pair found script bugs the reviewer alone missed, for 1.5 to 1.8 times the cost. A standard review runs the reviewer alone. Replays of two other merged branches tried `/code-review medium` before it, at about twice the cost: on Sonnet 5.5 the pair found a defect the reviewer alone missed in one of four runs (Claude Code 2.1.347, 2026-12-15), and on Sonnet 5.6 the reviewer alone took nine of twelve chances at a later-fixed defect, and the pair eight (2.1.354, 2026-12-22). A light review runs on Sonnet unless your working agreement names a model for the reviewer. Other plugins add review commands of their own, such as `/engineering:code-review` from Anthropic's [engineering plugin](https://github.com/anthropics/knowledge-work-plugins/tree/main/engineering), which checks a diff for security, performance and correctness.
- The Appendix C guards on every `Bash` call. `bash-guard` blocks a force push, `DROP TABLE` and skipping git hooks with `--no-verify` (or `git commit -n`), and `git-guard` blocks blanket staging (`git add -A`, `git add .`, `git add -u`, `git commit -a`), lets other commits through and asks you to approve each `git push`. A project changes any of these under `env` in its `.claude/settings.json`, setting each to `"allow"`, `"ask"` or `"block"`: `MINNEL_GIT_GUARD_STAGING` for blanket staging, `MINNEL_GIT_GUARD_COMMITS` for other commits, `MINNEL_GIT_GUARD_PUSHES` for pushes, and `MINNEL_BASH_GUARD` for everything `bash-guard` catches. Any other value counts as `"block"`. Claude Code has no switch for one plugin's hooks (checked on 2.1.331), so these settings are how a project relaxes a guard without disabling the plugin. Like any `env` value, they apply once Claude Code trusts the project folder. Where nobody can answer the prompt, as in a `-p` run, an "ask" is refused. Both guards read the command as text, so they catch slips, not a command hidden in a variable, an alias or `sh -c`.
- A test-directory guard that confines `test-writer`'s edits to test files. A file counts by its folder (`test/`, `tests/`, `__tests__/`, `spec/`, `specs/`, or one whose name ends in `Tests`, such as Swift's `Tests/` or .NET's `App.Tests/`) or by its name: `*_test.go`; `test_*.py`, `*_test.py` and `conftest.py`; and `*.test.<ext>` or `*.spec.<ext>`, where `<ext>` is a JavaScript or TypeScript extension. A production file named that way, such as `test_utils.py`, or kept in a folder whose name ends in `Tests`, counts too. It catches slips rather than a determined workaround: a file written through `Bash` isn't covered.
- A plan-recovery hook (§3). At startup, on resume, after `/clear` and after a compaction it names the active plan and its current stage, with a reminder to run `/minnel:accept` before the stage is marked done, and before a compaction it asks the summary to keep them. It names no plan when none is active, and `MINNEL_PLAN_RECOVERY=off` stops it naming plans at all. At each of those starts it also tells Claude the paths in the project's [paths file](#a-project-with-its-own-layout), if it has one. `MINNEL_PLAN_POINTER` names the file that holds the active-plan pointer, as the paths file's `planPointer` does, and wins over it.
- A check hook, off until a project sets `MINNEL_CHECK_COMMAND` under `env` in `.claude/settings.json` to a quick command, best a lint or type check of the edited file. After each `Write` or `Edit` it runs the command in the edited file's checkout, so a worktree session checks the worktree; when the project is a subfolder of its repository, it runs in that subfolder and skips edits outside it. The command gets the edited file's absolute path in `MINNEL_EDITED_FILE`, empty when the edit names no file, so it can check only what the edit touched. Guard it on the file type: `case "$MINNEL_EDITED_FILE" in *.py) ruff check "$MINNEL_EDITED_FILE" ;; esac` exits 0 for any other file. A test runner given a source file finds no tests and fails (`pytest` exits 5), so a test command needs a step that maps the edited file to its tests. Avoid the full suite: one that takes seconds now slows every edit as the project grows. `/minnel:scaffold` proposes a per-file command when one of the project's tools takes a single file, and times the command it proposes. When the command fails, Claude sees it beside the edit with the last 30 lines of output, each cut to 250 characters, as context rather than a blocking error: a change can stay red until its last step. Claude sees the failure; you don't. The first pass after a failure tells Claude the check is green again, a point to commit at (§7). Claude waits for the command after every edit, so a slow one slows every step. After two minutes Claude Code stops waiting and drops the hook's output, so Claude sees no failure.
- `/minnel:doctor`, which checks how the plugin is installed and wired for the project. It reports the plugin's version at each scope against the latest release tag (for project scope, the main checkout's, even in a worktree; for local scope, the one entry that sets the repository's version) and the command that updates it, the version of the copy that runs and whether an install has it (a copy synced from your claude.ai account or passed with `--plugin-dir` runs in their place), install entries that decide nothing (a worktree's own, a local-scope one listed after another, or one whose folder is gone), a `code-reviewer` agent beside `minnel:code-reviewer`, whether the Definition of Done and working agreement are found (and the agreement's rules file has no `paths:` line), whether the [paths file](#a-project-with-its-own-layout) is usable, whether git ignores `.claude/agent-memory/`, and whether `jq` is installed. Each finding comes with its fix. It changes nothing, so Claude can run it too. The version check reads the marketplace's GitHub tags; set `MINNEL_LATEST_VERSION` to skip that lookup.
- `/minnel:vacuum`, which sweeps Claude Code's auto memory across every project on the machine. Auto memory is kept for each project, and `/minnel:retro` audits only the folder of the project it runs in. The sweep lists every memory folder under `~/.claude/projects/` with its project's path, whether that path still exists, and its index. The path comes from a session transcript, or from the folder's own name once Claude Code has deleted the transcripts. It picks out the notes saved in a project they aren't about and says where each belongs: another project's folder, your own rules, or nowhere. It names the folders whose project is gone, and apart from them the quiet ones: at most two notes, with nothing changed in 30 days. Each gets its `claude purge --dry-run` command where the project's path is known; before Claude Code 2.1.288 the command was `claude project purge`. It changes nothing until you approve; then it moves the notes you approved for another folder, and Claude Code asks you to allow each read and write outside the project. It overwrites no note, deletes no folder and prunes nothing: a stale note in the right folder is the retro's. The [field notes](field-notes.md) say what Claude Code cleans up itself.
- An update notice. At startup, when a release newer than the loaded copy is out, Minnel says so and points to `/minnel:doctor` for the update command. It compares the loaded copy's version with the latest release tag of the repository the plugin's manifest names, which a background `git ls-remote` refreshes at most once a day into the plugin's data folder, so session start never waits on the network. The first session after an install says nothing, and offline the last release it found stands. The CLI shows the notice; the desktop app doesn't show a hook's message (checked on its Claude Code 2.1.331), so there Claude passes it on in its first reply. `MINNEL_UPDATE_CHECK=off` turns it off, and `MINNEL_LATEST_VERSION` names the latest release and skips the lookup.

The guards need `jq`. Without it they cannot read the tool call, and they let it through rather than block everything. The check hook and the update notice need it too, and do nothing without it, and the paths file goes unread. `/minnel:doctor` says whether it is installed. The bash and git guards also need `command-segments.awk`, which ships beside them; if it goes missing, they block every `Bash` call and say why.

The reviewer, the Definition of Done and the rituals have run on this repository across its releases, `/triage` several times. The bash and git guards have run here since 0.4.0, when this repository began running the plugin. `test-writer`, its test-directory guard and the scaffold ship as the appendices give them and have had less use. `/minnel:doctor` is new in 0.13.0, and the check hook and the update notice in 0.14.0. Treat `test-writer` and its guard, the scaffold, the doctor, the check hook and the update notice as starting points.

---

## Remove Minnel

You can turn Minnel off and keep it installed, move it to another scope, or take it out. Run each command in the repository it is about. A change takes effect in your next session.

**Turn it off in one repository.** This works for an install at any scope, and `enable` in place of `disable` turns it back on:

```bash
claude plugin disable minnel@minnel --scope local
```

To relax one guard and keep the rest, change its setting instead ([above](#install-this-plugin)).

**Move from a trial to user scope.** Remove the marketplace, then install again:

```bash
claude plugin marketplace remove minnel && claude plugin install minnel --marketplace minnelhq/minnel --scope user
```

Use this rather than `claude plugin uninstall`. A session in a worktree or a subfolder writes a local-scope entry of its own, and `uninstall` leaves that entry behind. The leftover then sets the version this repository loads, ahead of the user-scope install, so Minnel can stay on an old release here after you update it.

**Take it out.** Uninstall it at the scope you installed it at (`local`, `project` or `user`), then remove the marketplace:

```bash
claude plugin uninstall minnel@minnel --scope local
claude plugin marketplace remove minnel
```

The first command stops Minnel loading where that scope reached: this repository, or every one for a user-scope install. The second removes every install of Minnel on this machine, at any scope and in any repository, along with the entries worktrees left and the plugin's data folder. Leave it out if you use Minnel elsewhere. Another repository's settings keep their `minnel@minnel` line, which can bring Minnel back there if you add the marketplace again, so uninstall it in each one first. A copy synced from your claude.ai account is separate: remove it in claude.ai's plugin settings.

What stays, all of it yours to keep or delete:

- `.claude/settings.local.json`, or `.claude/settings.json` at project scope, with an empty `enabledPlugins`. If you had turned Minnel off with `disable`, its `false` can stay there, and it keeps a later install off in this repository. Delete the key, or the file if nothing else is in it.
- The files the scaffold wrote: `CLAUDE.md`, `.claude/rules/definition-of-done.md`, `docs/plans/`, `docs/backlog.md`, `docs/design/`, `CHANGELOG.md`, and `docs/architecture.md` if you asked for it. They are plain Markdown and work without the plugin, though `CLAUDE.md` names `/minnel:` commands that no longer exist.
- `.claude/minnel.json`, if you wrote one, and the reviewer's notes in `.claude/agent-memory/minnel-code-reviewer/`. Nothing reads either without the plugin.
- `MINNEL_*` settings under `env` in `.claude/settings.json`. They do nothing without the plugin.
- The `commit-msg` hook, if you asked for it. Git runs it, not the plugin, so it goes on checking commits. If you set `core.hooksPath` for it, and `.githooks/` holds no other hook, run `git config --local --unset core.hooksPath` and delete `.githooks/`. If you moved hooks from `.git/hooks` into `.githooks/`, move them back first. If the scaffold gave you a command that writes a stub instead, delete `commit-msg` from `hooks/` in the git directory as well.
- A cached copy under `~/.claude/plugins/cache/`, which nothing loads.

What the commands remove and leave was tested on Claude Code 2.1.358 (2026-12-30) in the CLI, with a scratch plugin.

---

## A project with its own layout

The hooks and rituals expect the methodology's default paths. A project that keeps a file elsewhere names it in `.claude/minnel.json`, committed with the project:

```json
{
  "definitionOfDone": "docs/definition-of-done.md",
  "backlog": "BACKLOG.md",
  "plans": "work/plans"
}
```

Give only the paths that differ, each relative to the project root:

| Key | Default |
|---|---|
| `definitionOfDone` | `.claude/rules/definition-of-done.md` |
| `backlog` | `docs/backlog.md` |
| `plans` | `docs/plans`, with finished plans in its `archive/` folder |
| `planPointer` | the backlog's Now section, else `CLAUDE.md`'s Active plan section |
| `changelog` | `CHANGELOG.md` |

The plan-recovery hook reads the file at each session start, looks for the plan where it says, and tells Claude the paths, which the rituals use in place of their defaults. After changing the file, start a new session or run `/clear`. The `code-reviewer` and `test-writer` subagents don't get the hook's line, so they read the file for the Definition of Done themselves. In a worktree, the worktree's own copy counts. `/minnel:scaffold` writes the file when you tell it a path differs.

Moving the Definition of Done has a cost. A file in `.claude/rules/` with no `paths:` line loads every session, but one elsewhere, as in the example above, loads only when a ritual or an agent reads it.

In the pointer, write the plan's path from the project root, such as `work/plans/<name>.md`. A bare `<name>.md` beside the pointer isn't found.

A path that is absolute, climbs with `..`, starts or ends with a space, or holds a character other than letters, digits, spaces and `. _ / -` is ignored, and the default applies. Nothing says so during a session. `/minnel:doctor` reports it, along with an unknown key, a file that isn't one JSON object and a path that doesn't exist.

Two things stay outside the file. Settings that change what a hook does, such as `MINNEL_GIT_GUARD_PUSHES`, stay under `env` in `.claude/settings.json`. The `commit-msg` hook (Appendix Q) runs under git, without the plugin, and keeps its own `CHANGELOG=` line. [ADR 0007](https://github.com/minnelhq/minnel/blob/main/docs/design/0007-name-a-projects-paths-in-a-file.md) gives the reasons.

### A project in a subfolder of its repository

In a repository with several projects, start Claude in the project's own folder. The plan-recovery hook, `/minnel:doctor` and the retro's audit then use the nearest folder, from there up, that holds one of these:

- `.claude/minnel.json`
- `.claude/rules/definition-of-done.md`
- `docs/backlog.md`

When no folder has one, they use the repository's root, so starting Claude in a plain source folder still finds the repository's plan. A project that keeps everything in its own `CLAUDE.md` has none of the three: give it a `.claude/minnel.json` holding `{}`.

Paths are relative to the project's folder. When Claude is working in another folder, the hook's lines name the project's.

With Claude Code's sandbox on, `git commit` can fail with an `index.lock` error in a session started in a subfolder, because the repository's `.git` can be outside the folders Claude may write to. Claude Code's [sandbox troubleshooting](https://code.claude.com/docs/en/sandbox-troubleshooting#git-index-lock) page covers it.

After `claude --worktree`, run from the project's folder, the session starts at the new worktree's root (seen on 2.1.354), so the project isn't found. Start Claude in the project's folder inside the worktree instead.

Install the plugin for one project from that project's folder. A project-scope install counts only in sessions started in the folder it was made from, and a local-scope one counts across the repository, its worktrees included.

---

## The shape of a plugin

Claude Code prefers **convention over configuration**: get the directory shape right and components are discovered automatically. This repository's plugin:

```
plugin/
├── .claude-plugin/
│   └── plugin.json          # Manifest: name, description, author, licence
├── agents/                  # Subagents, one .md file each
│   ├── code-reviewer.md
│   └── test-writer.md
├── skills/                  # One subdirectory per skill
│   ├── plan/SKILL.md        # the six rituals
│   ├── accept/SKILL.md
│   ├── retro/SKILL.md
│   ├── release/SKILL.md
│   ├── wrap/SKILL.md
│   ├── triage/SKILL.md
│   ├── premerge/SKILL.md    # starts the pre-merge review
│   ├── doctor/SKILL.md      # checks the install
│   ├── vacuum/SKILL.md      # sweeps auto memory across projects
│   └── scaffold/            # writes the project files
│       ├── SKILL.md
│       └── templates/       # includes commit-msg, the Appendix Q git hook
├── hooks/
│   └── hooks.json           # Same format as settings.json hooks
└── scripts/                 # Hook scripts, the retro's audit, the doctor, the sweep
    ├── bash-guard.sh
    ├── git-guard.sh
    ├── command-segments.awk # splits a command line for the two guards
    ├── tests-dir-guard.sh
    ├── config-audit.sh      # read-only; /retro runs it before pruning
    ├── plan-recovery.sh     # names the active plan at start and compaction
    ├── check-hook.sh        # runs the project's check after each edit
    ├── update-check.sh      # says at startup when a newer release is out
    ├── doctor.sh            # read-only; /doctor runs it
    ├── memory-folders.sh    # read-only; /vacuum starts from it
    └── tests/
        ├── guards.sh        # the guards, the hooks and the read-only scripts
        ├── commit-msg.sh    # the commit-msg hook in throwaway repositories
        ├── all-awks.sh      # runs both under each installed awk
        ├── mutate.sh        # checks a case notices each behaviour removed
        └── mutate.py        # the runner mutate.sh starts
```

A plugin can also bundle `commands/`, `.mcp.json` (MCP servers), `.lsp.json`, `monitors/`, `output-styles/` and `bin/` (executables added to `PATH`); consult the plugin component reference for the full auto-discovered set.

The manifest needs only a `name`; `claude plugin validate` warns when `version`, `description` or `author` is missing. A minimal one:

```json
{
  "name": "my-methodology",
  "description": "An opinionated, file-first Claude Code operating model for solo developers.",
  "version": "0.1.0"
}
```

Four rules that prevent the usual silent failures:

- **Component folders live at the plugin root, never inside `.claude-plugin/`.** Nesting them there makes the plugin load while its components silently vanish. It is the most common structural mistake.
- **Use `${CLAUDE_PLUGIN_ROOT}` for every intra-plugin path.** A hook that references `./scripts/git-guard.sh` by an absolute or home-relative path works on your machine and breaks on anyone else's. `${CLAUDE_PLUGIN_ROOT}/scripts/git-guard.sh` is portable. Quote it in a hook command, as in `"${CLAUDE_PLUGIN_ROOT}"/scripts/git-guard.sh`, so an install path with a space still runs.
- **`.claude/rules/` is not a plugin component directory.** Rules load from the *project*, not from a plugin. Verified on Claude Code v2.1.181 (2026-06-19): with a test plugin enabled, its bundled `rules/` (and `.claude/rules/`) never fired while its commands did, and the plugin component reference omits `rules/` from the auto-discovered set. The 2026-11-23 docs check agrees, and adds that a plugin's own `CLAUDE.md` is not loaded either. So ship project conventions (the Definition of Done especially) as a skill that writes them into the project, as this plugin's scaffold does, or as instructions in the agents that need them.
- **Prefer `skills/` to `commands/`.** The plugin docs call `commands/` the older format; it still loads. A skill with `disable-model-invocation: true` runs only when you invoke it by name, which is the property the methodology's skills and commands section (§10) wants from a ritual that writes or runs at a moment you choose.

After install, a plugin's skills are **namespaced** under the plugin name, e.g. `/my-methodology:retro`, and its agents become `my-methodology:<agent>`. That avoids collisions with a project's own.

---

## What to package, and what to leave out

How this plugin maps the methodology's appendices and its templates:

| Methodology piece | Plugin component | Notes |
|---|---|---|
| `code-reviewer`, `test-writer` (Appendix A, B) | `agents/*.md` | See the agent caveat below |
| Project hooks + git guard (Appendix C) | `hooks/hooks.json` + `scripts/` | Hook format is identical to `settings.json` |
| `/plan`, `/retro`, `/release`, `/wrap`, `/triage` (Appendices J, L–N, P) | `skills/<name>/SKILL.md` | `disable-model-invocation: true`, so they run only when you name them |
| `/accept` (Appendix K) | `skills/accept/SKILL.md` | No `disable-model-invocation`: Claude runs it before it reports a stage done |
| `/premerge` (Appendix R) | `skills/premerge/SKILL.md` | No `disable-model-invocation`: it writes only the run's record in the plan, and Claude runs it before a merge |
| None: the plugin's own install check | `skills/doctor/SKILL.md` + `scripts/doctor.sh` | `/minnel:doctor`; no `disable-model-invocation`, since it only reports |
| None: the plugin's sweep of auto memory across projects | `skills/vacuum/SKILL.md` + `scripts/memory-folders.sh` | `/minnel:vacuum`; `disable-model-invocation: true`, since it moves notes once you approve |
| None: the plugin's own update notice | `hooks/hooks.json` + `scripts/update-check.sh` | A `SessionStart` hook at startup |
| Plan, Definition of Done, backlog, ADR and changelog skeletons (Appendices D–H) | `skills/scaffold/` | Writes them into the project; a plugin cannot bundle `.claude/rules/` |
| `CLAUDE.md` starter template (`templates/CLAUDE.template.md`) | `skills/scaffold/` | Writes it into the project as `CLAUDE.md` |
| Architecture document skeleton (`templates/architecture.template.md`) | `skills/scaffold/` | Writes it into the project as `docs/architecture.md`, only if you ask for it |
| Git `commit-msg` hook (Appendix Q) | `skills/scaffold/templates/commit-msg` | A git hook, not a plugin hook: it has to sit in the project's hooks directory to run |
| `add-importer` and similar (Appendix I) | not shipped | An illustration; project-specific procedures stay in the project's `.claude/skills/` |
| Security checklist (Appendix O) | not shipped | A judgement list to run, not an action to automate |

Each shipped artefact also appears in its appendix or in `templates/`, so the document stays readable without the plugin. This repository's consistency hook compares every pair and flags drift. Four helper scripts are the exception: Appendices B, C and L name `tests-dir-guard.sh`, `plan-recovery.sh`, `check-hook.sh` and `config-audit.sh` and say where they sit in the plugin, rather than reproducing them. The doctor and the update notice have no appendix at all: `/minnel:doctor`, `doctor.sh` and `update-check.sh` concern the plugin's own install, so they ship only with it. Nor does the sweep: `/minnel:vacuum` and `memory-folders.sh` work on Claude Code's own folders across projects, not on one project's files, so they too ship only with the plugin.

**One important agent caveat.** Plugin-shipped subagents support `name`, `description`, `model`, `effort`, `maxTurns`, `tools`, `disallowedTools`, `skills`, `memory`, `background`, `isolation` (only `worktree`) and a few others. For security reasons they do **not** support `hooks`, `mcpServers`, `permissionMode` or `initialPrompt` in frontmatter; those are silently ignored when an agent loads from a plugin. So the `test-writer` agent's frontmatter `PreToolUse` guard (Appendix B) will not travel inside the plugin. This plugin moves that guard to `hooks/hooks.json`. A `PreToolUse` hook receives `agent_type` (here `minnel:test-writer`) when a subagent makes the call, so `tests-dir-guard.sh` acts on that agent's edits and lets every other edit through.

**Curate, do not dump.** The fastest way to build a bad plugin is to copy your whole `.claude/` directory into it. That carries your machine-specific paths, personal endpoints, and experiment-grade half-skills into something other people install. A plugin is a product, not a backup of your setup. Decide deliberately what is general (ships) versus what is project-specific or personal (stays local). This repository's own `.claude/`, tuned for a documentation project, stays out of the plugin for that reason.

---

## Migration path (you already have most of it)

If the methodology is already running in a project, conversion is mechanical:

1. `mkdir -p my-methodology/.claude-plugin` and write `plugin.json`.
2. `cp -r .claude/agents my-methodology/`, same for `skills/`. Turn each `.claude/commands/<name>.md` into `skills/<name>/SKILL.md` with a `name` in its frontmatter, keeping `disable-model-invocation: true` where the command has it. Positional arguments count from zero (`$0` is the first, `$1` the second), so prefer `$ARGUMENTS` where one argument is expected.
3. Move your `settings.json` hooks into `hooks/hooks.json` (the format is the same, under a top-level `"hooks"` key) and rewrite script paths to `${CLAUDE_PLUGIN_ROOT}/...`. Move any agent frontmatter hooks there too.
4. Check it: `claude plugin validate ./my-methodology`, then `claude --plugin-dir ./my-methodology plugin details my-methodology` to list what loaded. Run each component once in a scratch project before you trust it.
5. When you want others to install it, publish through a **marketplace**: a `.claude-plugin/marketplace.json` that lists the plugin and points at its source (a GitHub repo is the common host; a subdirectory such as `./plugin` works). Installers then run `claude plugin install my-methodology@your-marketplace`.

---

## Recommended sequencing

Don't build the whole plugin up front. Run the methodology unpackaged in one real project until the agents, hooks, and a handful of skills have earned their place through use. The retro habit (§8) tells you which pieces are worth keeping. *Then* package the proven set. A plugin assembled from battle-tested components is a product; one assembled from speculation is a liability you have to maintain.

When you package it for others, the plugin and the document are a pair: ship the plugin as the adoptable artefact, keep the document as the rationale that explains *why* each component is shaped the way it is. The document earns trust; the plugin earns adoption.
