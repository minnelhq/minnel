# Plugin guide

*How to install, set up, configure, update and remove Minnel's Claude Code plugin. Last updated 2026-12-31.*

Minnel ships as a Claude Code plugin. This guide is for someone using it: installing it, setting up a project, changing what it does, updating it and taking it out. The [methodology](methodology.md) says what each piece is for. To package a setup of your own, see Anthropic's [Create a plugin](https://code.claude.com/docs/en/plugins/create).

> **Versioning note.** Plugin mechanics move quickly. A claim below that depends on Claude Code's version gives the version and date it was checked. Update Claude Code if `claude plugin` is not recognised.

---

## Install

This repository ships the methodology as a plugin in `plugin/`, listed by a marketplace at the repository root. From a terminal, on Claude Code 2.1.292 or later, try it in one repository first. Run this in it:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope local
```

To use Minnel in every repository, install it at user scope instead:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope user
```

This adds the marketplace to your user settings if you haven't added it yet, then installs the plugin. The one-step install, which needs v2.1.292, was checked against `claude plugin install --help` on v2.1.330. Inside a session, `/plugin install minnel --marketplace minnelhq/minnel` does the same from 2.1.275, after asking you to confirm the marketplace. From the shell before 2.1.292, add the marketplace first:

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

Every scope brings the guards: they check each `Bash` command Claude runs, and by default `git push` waits for your approval. At user scope that holds in repositories that never adopted Minnel too. [Settings](#settings) says how a project changes what they do.

- Outside a git repository, a local-scope install loads only in sessions started in the folder you installed it in.
- Claude Code doesn't add `.claude/settings.local.json` to `.gitignore` when it installs a plugin, so add it yourself if `git status` lists it.
- The one-step form adds the marketplace to your user settings at any scope; `claude plugin marketplace add` takes its own `--scope`.
- Inside a session, `/plugin` opens the same catalogue.

Where Minnel loads was tested on Claude Code 2.1.358 (2026-12-30) in the CLI, with a scratch plugin.

---

## Set up a project

In each project that adopts Minnel:

1. Run `/minnel:scaffold`. A plugin cannot ship project files, so the scaffold writes them, filled in with the conventions it asks you for.
    - **What it writes:** `CLAUDE.md`, the Definition of Done rule, `docs/plans/`, `docs/backlog.md`, `docs/design/` and `CHANGELOG.md`, and `docs/architecture.md` if you ask for it. It skips any file that already exists, and each write under `.claude/` asks for your approval.
    - **What it asks:** first it reads what the project shows (its manifests' commands, `git log`, an existing changelog, a gitignored notes folder). Then it asks you in one message for its conventions, each with a proposed answer. The questions cover the commands, language and dates, commit style, changelog format, private notes, where the active-plan pointer lives, the review gate and the model the reviewer runs on, each guard's setting, the check hook's command, the Appendix Q `commit-msg` hook and whether to write an architecture document.
    - **Settings and the git hook:** it writes any guard you change and the check command under `env` in `.claude/settings.json`, and installs the `commit-msg` hook if you ask for it.
    - **The architecture document:** if you decline it, the scaffold leaves the pointers to it out of the `CLAUDE.md` it writes. If the project already keeps one elsewhere, it points them there.
    - **The working agreement:** if the project keeps it in `.claude/rules/working-agreement.md`, the scaffold leaves the Working agreement section out of `CLAUDE.md` and skips the review-gate question, the reviewer's model included. Add the model line to that file yourself if you want one.
2. Fill in the placeholders it reports. The invariants in `CLAUDE.md` come first: the scaffold can't know them.
3. Use the rituals as the methodology describes under skills and rituals (§10): `/minnel:plan`, `/minnel:accept`, `/minnel:retro`, `/minnel:release`, `/minnel:wrap` and `/minnel:triage`.
4. Before merging a branch, run `/minnel:premerge`, or let Claude run it: it starts `minnel:code-reviewer` on the branch ([The reviewer and test-writer](#the-reviewer-and-test-writer)).
5. After installing or updating, run `/minnel:doctor` to check the install ([The doctor](#the-doctor)).

---

## What runs once installed

Once Minnel is installed, these are active. [Settings](#settings) lists what a project can change.

### The reviewer and test-writer

The `code-reviewer` and `test-writer` subagents are listed as `minnel:code-reviewer` and `minnel:test-writer`.

`minnel:code-reviewer` is the pre-merge review the working agreement asks for, and `/minnel:premerge` starts it on the branch at a depth sized to the change: it checks the branch against the Definition of Done and the project's invariants, and keeps what it learns in its memory. For a thorough review, the kind a hook, guard or script gets, `/minnel:premerge` runs `/code-review high` on the review's range first, then has the reviewer confirm, reject or re-rate its findings beside the Definition of Done. A standard review runs the reviewer alone. A light review runs on Sonnet unless your working agreement names a model for the reviewer. Trials on merged branches set which depth runs `/code-review` first; the [field notes](field-notes.md#code-review-before-the-reviewer) have their figures.

Claude Code's bundled `/code-review` skill (alias `/review`) is another tool. It hunts for bugs in the current diff, a branch, a pull request or a revision range, at a level you pick, and can apply its fixes. Run it for a second look at the code whenever you like, but a `/code-review` run is not the pre-merge review. Other plugins add review skills of their own, such as `/engineering:code-review` from Anthropic's [engineering plugin](https://github.com/anthropics/knowledge-work-plugins/tree/main/engineering), which checks a diff for security, performance and correctness.

### The guards

The Appendix C guards run on every `Bash` call. `bash-guard` blocks a force push, `DROP TABLE` and skipping git hooks with `--no-verify` (or `git commit -n`), and `git-guard` blocks blanket staging (`git add -A`, `git add .`, `git add -u`, `git commit -a`), lets other commits through and asks you to approve each `git push`. A project sets each of these to allow, ask or block ([Settings](#settings)). Both guards read the command as text, so they catch slips, not a command hidden in a variable, an alias or `sh -c`.

A test-directory guard confines `test-writer`'s edits to test files. A file counts by its folder (`test/`, `tests/`, `__tests__/`, `spec/`, `specs/`, or one whose name ends in `Tests`, such as Swift's `Tests/` or .NET's `App.Tests/`) or by its name: `*_test.go`; `test_*.py`, `*_test.py` and `conftest.py`; and `*.test.<ext>` or `*.spec.<ext>`, where `<ext>` is a JavaScript or TypeScript extension. A production file named that way, such as `test_utils.py`, or kept in a folder whose name ends in `Tests`, counts too. It catches slips rather than a determined workaround: a file written through `Bash` isn't covered.

### The plan-recovery hook

At startup, on resume, after `/clear` and after a compaction, the plan-recovery hook (§3) names the active plan and its current stage, with a reminder to run `/minnel:accept` before the stage is marked done. Before a compaction it asks the summary to keep them. It names no plan when none is active, and `MINNEL_PLAN_RECOVERY=off` stops it naming plans at all. At each of those starts it also tells Claude the paths in the project's [paths file](#a-project-with-its-own-layout), if it has one. `MINNEL_PLAN_POINTER` names the file that holds the active-plan pointer, as the paths file's `planPointer` does, and wins over it.

### The check hook

The check hook is off until a project sets `MINNEL_CHECK_COMMAND` under `env` in `.claude/settings.json` to a quick command, best a lint or type check of the edited file.

After each `Write` or `Edit` it runs the command in the edited file's checkout, so a worktree session checks the worktree. When the project is a subfolder of its repository, it runs in that subfolder and skips edits outside it.

The command gets the edited file's absolute path in `MINNEL_EDITED_FILE`, empty when the edit names no file, so it can check only what the edit touched. Guard it on the file type. This one exits 0 for any file that isn't Python:

```sh
case "$MINNEL_EDITED_FILE" in *.py) ruff check "$MINNEL_EDITED_FILE" ;; esac
```

A test runner given a source file finds no tests and fails (`pytest` exits 5), so a test command needs a step that maps the edited file to its tests. Avoid the full suite: one that takes seconds now slows every edit as the project grows. `/minnel:scaffold` proposes a per-file command when one of the project's tools takes a single file, and times the command it proposes.

When the command fails, Claude sees it beside the edit with the last 30 lines of output, each cut to 250 characters, as context rather than a blocking error: a change can stay red until its last step. Claude sees the failure; you don't. The first pass after a failure tells Claude the check is green again, a point to commit at (§7).

Claude waits for the command after every edit, so a slow one slows every step. After two minutes Claude Code stops waiting and drops the hook's output, so Claude sees no failure.

### The doctor

`/minnel:doctor` checks how the plugin is installed and wired for the project. It reports:

- the plugin's version at each scope against the latest release tag (at project or local scope, for the entry that sets the repository's version) and the command that updates it;
- the version of the copy that runs and whether an install has it (a copy synced from your claude.ai account or passed with `--plugin-dir` runs in their place);
- install entries that decide nothing (this folder's own when another is listed first, or one whose folder is gone);
- a `code-reviewer` agent beside `minnel:code-reviewer`;
- whether the Definition of Done and working agreement are found (and the agreement's rules file has no `paths:` line);
- whether the [paths file](#a-project-with-its-own-layout) is usable;
- whether git ignores `.claude/agent-memory/`;
- whether `jq` is installed.

Each finding comes with its fix. It changes nothing, so Claude can run it too. The version check reads the marketplace's GitHub tags; set `MINNEL_LATEST_VERSION` to skip that lookup.

### The memory sweep

`/minnel:vacuum` sweeps Claude Code's auto memory across every project on the machine. Auto memory is kept for each project, and `/minnel:retro` audits only the folder of the project it runs in.

The sweep lists every memory folder under `~/.claude/projects/` with its project's path, whether that path still exists, and its index. The path comes from a session transcript, or from the folder's own name once Claude Code has deleted the transcripts. It picks out the notes saved in a project they aren't about and says where each belongs: another project's folder, your own rules, or nowhere. It names the folders whose project is gone, and apart from them the quiet ones: at most two notes, with nothing changed in 30 days. Each gets its `claude purge --dry-run` command where the project's path is known; before Claude Code 2.1.288 the command was `claude project purge`.

It changes nothing until you approve; then it moves the notes you approved for another folder, and Claude Code asks you to allow each read and write outside the project. It overwrites no note, deletes no folder and prunes nothing: a stale note in the right folder is the retro's. The [field notes](field-notes.md) say what Claude Code cleans up itself.

### The update notice

At startup, when a release newer than the loaded copy is out, Minnel says so and points to `/minnel:doctor` for the update command. It compares the loaded copy's version with the latest release tag of the repository the plugin's manifest names, which a background `git ls-remote` refreshes at most once a day into the plugin's data folder, so session start never waits on the network. The first session after an install says nothing, and offline the last release it found stands. The CLI shows the notice; the desktop app doesn't show a hook's message (checked on its Claude Code 2.1.331), so there Claude passes it on in its first reply. `MINNEL_UPDATE_CHECK=off` turns it off, and `MINNEL_LATEST_VERSION` names the latest release and skips the lookup.

### What they need

The guards need `jq`. Without it they cannot read the tool call, and they let it through rather than block everything. The check hook and the update notice need it too, and do nothing without it, and the paths file goes unread. `/minnel:doctor` says whether it is installed. The bash and git guards also need `command-segments.awk`, which ships beside them; if it goes missing, they block every `Bash` call and say why.

---

## Settings

A project changes what the guards and hooks do under `env` in its `.claude/settings.json`:

```json
{
  "env": {
    "MINNEL_GIT_GUARD_PUSHES": "allow",
    "MINNEL_UPDATE_CHECK": "off"
  }
}
```

The four guard settings each take `"allow"`, `"ask"` or `"block"`:

| Setting | Default | What it covers |
|---|---|---|
| `MINNEL_BASH_GUARD` | `"block"` | Everything `bash-guard` catches |
| `MINNEL_GIT_GUARD_STAGING` | `"block"` | Blanket staging |
| `MINNEL_GIT_GUARD_COMMITS` | `"allow"` | Other commits |
| `MINNEL_GIT_GUARD_PUSHES` | `"ask"` | Pushes |

Any other value counts as `"block"`. Claude Code has no switch for one plugin's hooks (checked on 2.1.331), so these settings are how a project relaxes a guard without disabling the plugin. Where nobody can answer the prompt, as in a `-p` run, an "ask" is refused. In `auto` mode an "ask" still prompts you, and an "allow" leaves the call to Claude Code's classifier, which lets a push to the repository's own remote through ([field notes](field-notes.md#the-starting-permission-mode)).

The hooks and the doctor read five more:

| Setting | Default | What it does |
|---|---|---|
| `MINNEL_CHECK_COMMAND` | unset | The command [the check hook](#the-check-hook) runs |
| `MINNEL_PLAN_RECOVERY` | on | `"off"` stops the hook naming plans |
| `MINNEL_PLAN_POINTER` | unset | The file with the active-plan pointer |
| `MINNEL_UPDATE_CHECK` | on | `"off"` turns the update notice off |
| `MINNEL_LATEST_VERSION` | unset | The latest release, such as `0.27.0` |

- With `MINNEL_CHECK_COMMAND` unset, the check hook does nothing. The hook sets one variable for the command it runs: `MINNEL_EDITED_FILE`, the edited file's path.
- With `MINNEL_PLAN_RECOVERY` off, [the plan-recovery hook](#the-plan-recovery-hook) still tells Claude the paths file's paths.
- `MINNEL_PLAN_POINTER` is a path from the project root. It wins over the paths file's `planPointer`.
- With `MINNEL_LATEST_VERSION` set, the doctor and [the update notice](#the-update-notice) skip their lookup of the latest release tag.

Like any `env` value, a setting applies once Claude Code trusts the project folder. Where a project keeps its files is not a setting here: that goes in the [paths file](#a-project-with-its-own-layout).

---

## Update

To move to a later release, update the plugin:

```bash
claude plugin update minnel@minnel
```

The command refreshes the marketplace before it looks for a new version; `claude plugin marketplace update minnel` refreshes only the catalogue and leaves the install where it is. The new version loads in your next session, or after `/reload-plugins`. An install moves only when a release raises the plugin's version. `CHANGELOG.md` says what each release changed.

An update changes the plugin, not the files `/minnel:scaffold` wrote into your project. When a release changes one of their templates in a way an existing project needs, its changelog entry opens with a "Project files to change" line: each file, and the edit to make. Read that line for every release you skipped. Entries up to 0.28.0 have none. The last of those releases to change a template was 0.25.0, so if you ran the scaffold before it, compare your files with [the current templates](https://github.com/minnelhq/minnel/tree/main/plugin/skills/scaffold/templates).

Without `--scope`, the update picks the most specific scope Minnel is installed at for the current project: local, then project, then user (from Claude Code 2.1.281). That may not be the install that loads ([When the wrong version loads](#when-the-wrong-version-loads)), so take the scope from `/minnel:doctor`. Pass `--scope user` to update the user-scope install as well.

Installs don't move by themselves, because auto-update is off by default for a third-party marketplace. You can turn it on in `/plugin`'s Marketplaces tab. Either way, Minnel says at startup when a newer release is out ([The update notice](#the-update-notice)).

When Minnel is synced to your claude.ai account, the desktop app runs that copy in place of the install; refresh it in claude.ai's plugin settings instead ([When the wrong version loads](#when-the-wrong-version-loads)).

---

## When the wrong version loads

Each install is an entry in the list `claude plugin list --json` prints: one for user scope, and one for each folder at project or local scope. A session can add an entry for the folder it starts in, such as a worktree. When several apply to a repository, the first one listed sets the version, whatever its scope, in every worktree and subfolder where Minnel loads. The user-scope entry applies everywhere. A project- or local-scope one applies when its folder is in the repository, and still does after that folder is deleted, if the folder it was in is part of the repository.

So an old entry listed first keeps an old version loading, even when another entry is current. `/minnel:doctor` finds the entry that decides and gives the command that updates it, with its scope:

```bash
claude plugin update minnel@minnel --scope project
```

Run anywhere in the repository, that command moves the first entry listed at the scope it names. Don't reinstall instead: a reinstalled entry goes to the end of the list, so an older one ahead of it still decides. Tested on Claude Code 2.1.358 (2026-12-30) in the CLI, with a scratch plugin; the [field notes](field-notes.md#which-install-entry-sets-the-version) have the cases, and what the desktop app did in a worktree. A copy synced from your claude.ai account overrides all of this in the desktop app, as described below.

When two copies of a plugin share a name, only one loads, and the CLI and the desktop app choose differently:

- In the CLI, a copy passed with `--plugin-dir` replaces any installed one for that session. A copy synced from your claude.ai account loses to a local install.
- The desktop app does the reverse: when Minnel is synced to your account from claude.ai's plugin settings, the app loads that copy in place of every local install. `claude plugin update` then changes nothing the app runs; refresh the synced copy in claude.ai's plugin settings, and the app fetches it at its next session start.

On macOS the app's log (`~/Library/Logs/Claude/main.log`) names the copy it chose: `exists in both remote and local. Using remote.` means the synced one. Tested on Claude Code 2.1.334 in the CLI and desktop app 18.19841.1 (2026-12-02); the [field notes](field-notes.md#two-copies-of-a-plugin-with-one-name) have the cases, two installs from different marketplaces among them.

---

## Let Claude start a ritual

Claude runs `/minnel:accept` itself before it reports a stage or change done (§10). The other rituals and `/minnel:scaffold` are user-only skills: each sets `disable-model-invocation: true`, so Claude never starts one by itself. A message that asks for one in words ("run triage") doesn't start it, and Claude may run another installed skill whose description matches instead. To have Claude run one as part of a request, name it in full after some other text, as a separate word with no punctuation attached: "run /minnel:triage", or "check the branch, then /minnel:retro". The [Claude Code skills docs](https://code.claude.com/docs/en/skills) count a skill named this way as your permission for that message. Claude can run it while it responds, if your wording asks for it. A message that starts with the name runs the skill straight away. Tested on Claude Code 2.1.330, in the CLI (2026-11-25) and the desktop app (2026-11-24).

The `skillOverrides` setting, which changes whether Claude sees a skill, doesn't apply to plugin skills. If you want Claude to start a ritual unprompted, when a task looks like one, there are two routes:

- Copy the skill's folder into `.claude/skills/` and delete the `disable-model-invocation` line from its `SKILL.md`. The copy loads beside the plugin's, as `/triage` next to `/minnel:triage`. Give a copy of `plan` another name, because a project skill named `plan` replaces the built-in `/plan` in a terminal session. A copy of `retro` also needs the plugin's `scripts/config-audit.sh`: put the script in the copied folder, and change `${CLAUDE_PLUGIN_ROOT}/scripts/` to `${CLAUDE_SKILL_DIR}/` in both places the `SKILL.md` names it. A copy of `vacuum` needs `scripts/memory-folders.sh` the same way. The copy doesn't change when the plugin updates, so compare it with each release.
- Fork the plugin, remove the key from the skills you want, and install the fork in place of Minnel. You then merge each upstream release yourself.

The plugin keeps the key on seven of its ten skills: the methodology's skills and rituals section (§10) asks it of every ritual except `/minnel:accept`, the scaffold writes project files, and `/minnel:vacuum` moves notes between projects' memory folders. `/minnel:doctor`, like `/minnel:accept`, only reports, and `/minnel:premerge` changes no file except the record of the run in the active plan, and the working agreement asks Claude to run it before a merge. A project copy can loosen a skill but can't tighten one, because the plugin's version still loads beside it.

For a skill of your own, the test for who drives is side effects and timing. By default Claude can start a skill when its description matches the task, as well as you by name. Set `disable-model-invocation: true` on one that writes, commits or publishes, or that you run at a moment of your choosing. Leave it off for a check that only reports and whose due point the plan shows, for a skill whose only write is its own record and that the working agreement asks Claude to run, and for Claude's own capabilities, such as the importer skill (Appendix I). A file in `.claude/commands/` is the [older format and still works](https://code.claude.com/docs/en/skills), and the same key decides who drives it. Move a ritual you copied there to `.claude/skills/<name>/SKILL.md` when you next edit it.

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

Two things stay outside the file. Settings that change what a hook does, such as `MINNEL_GIT_GUARD_PUSHES`, stay under `env` in `.claude/settings.json` ([Settings](#settings)). The `commit-msg` hook (Appendix Q) runs under git, without the plugin, and keeps its own `CHANGELOG=` line. [ADR 0007](https://github.com/minnelhq/minnel/blob/main/docs/design/0007-name-a-projects-paths-in-a-file.md) gives the reasons.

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

## Remove Minnel

You can turn Minnel off and keep it installed, move it to another scope, or take it out. Run each command in the repository it is about. A change takes effect in your next session.

**Turn it off in one repository.** This works for an install at any scope, and `enable` in place of `disable` turns it back on:

```bash
claude plugin disable minnel@minnel --scope local
```

To relax one guard and keep the rest, change its setting instead ([Settings](#settings)).

**Move from a trial to user scope.** Remove the marketplace, then install again:

```bash
claude plugin marketplace remove minnel && claude plugin install minnel --marketplace minnelhq/minnel --scope user
```

Use this rather than `claude plugin uninstall`. A session in a worktree or a subfolder writes a local-scope entry of its own, and `uninstall` leaves that entry behind. The leftover is listed ahead of the new user-scope install, so it sets the version this repository loads, and Minnel can stay on an old release here after you update the user-scope one. If you had turned the trial off, run `claude plugin enable minnel@minnel --scope local` afterwards, or Minnel stays off in this repository.

**Take it out.** Uninstall it at the scope you installed it at (`local`, `project` or `user`), then remove the marketplace:

```bash
claude plugin uninstall minnel@minnel --scope local
claude plugin marketplace remove minnel
```

The first command stops Minnel loading where that scope reached: this repository, or every one for a user-scope install. The second removes every install of Minnel on this machine, at any scope and in any repository, along with the entries worktrees left and the plugin's data folder. Leave it out if you use Minnel elsewhere. Another repository's settings keep their `minnel@minnel` line, which can bring Minnel back there if you add the marketplace again, so uninstall it in each one first. A copy synced from your claude.ai account is separate: remove it in claude.ai's plugin settings.

If Minnel didn't suit you, [say where you got stuck](https://github.com/minnelhq/minnel/issues/new?template=tried-minnel.yml). Only two of the form's questions need an answer.

What stays, all of it yours to keep or delete:

- `.claude/settings.local.json`, or `.claude/settings.json` at project scope, with an empty `enabledPlugins`. If you had turned Minnel off with `disable`, its `false` can stay there, and it keeps a later install off in this repository. Delete the key, or the file if nothing else is in it.
- The files the scaffold wrote: `CLAUDE.md`, `.claude/rules/definition-of-done.md`, `docs/plans/`, `docs/backlog.md`, `docs/design/`, `CHANGELOG.md`, and `docs/architecture.md` if you asked for it. They are plain Markdown and work without the plugin, though `CLAUDE.md` names `/minnel:` skills that no longer exist.
- `.claude/minnel.json`, if you wrote one, and the reviewer's notes in `.claude/agent-memory/minnel-code-reviewer/`. Nothing reads either without the plugin.
- `MINNEL_*` settings under `env` in `.claude/settings.json`. They do nothing without the plugin.
- The `commit-msg` hook, if you asked for it. Git runs it, not the plugin, so it goes on checking commits. Delete the `commit-msg` file from the folder the scaffold put it in: `.githooks/`, `.husky/` or the hooks folder you already had. If you set `core.hooksPath` for it, and `.githooks/` now holds no other hook, run `git config --local --unset core.hooksPath` as well. If you moved hooks from `.git/hooks` into `.githooks/`, move them back first. If the scaffold gave you a command that writes a stub instead, delete `commit-msg` from `hooks/` in the git directory as well.
- A cached copy under `~/.claude/plugins/cache/`, which nothing loads.

What the commands remove and leave was tested on Claude Code 2.1.358 (2026-12-30) in the CLI, with a scratch plugin.

---

## How much use each piece has had

The reviewer, the Definition of Done and the rituals have run on this repository across its releases, `/triage` several times. The reviewer has also run on eleven of the author's other projects, and most of them keep a Definition of Done, a backlog and plans. The oldest took it up in June 2026, and nine of them in November or December of that year. Eight are public. Six are mainly Python: a mail backup tool ([mailcellar](https://github.com/mailcellar/mailcellar)), a comic-strip renderer ([comic-spec](https://github.com/tcrossland/comic-spec)), a trading backtest ([stat-arb-from-scratch](https://github.com/tcrossland/stat-arb-from-scratch)), a Gmail MCP server ([gmail-mcp](https://github.com/tcrossland/gmail-mcp)), an archive of Claude Code sessions ([gleanings](https://github.com/tcrossland/gleanings)) and a Claude plugin ([github-curator](https://github.com/tcrossland/github-curator)). Two are Rust: an image tracer ([kento](https://github.com/tcrossland/kento)) and a JPEG decoder ([kento-jpeg](https://github.com/tcrossland/kento-jpeg)). The bash and git guards have run here since 0.4.0, when this repository began running the plugin. `test-writer`, its test-directory guard and the scaffold ship as the appendices give them and have had less use. `/minnel:doctor` is new in 0.13.0, and the check hook and the update notice in 0.14.0. Treat `test-writer` and its guard, the scaffold, the doctor, the check hook and the update notice as starting points.
