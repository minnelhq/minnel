# Plan: 0.14.0   (approved 2026-12-02)

**Status:** Stage 1 not started.

## Goal
Ship the backlog's two 0.14.0 items. First, find by test what `claude plugin update --scope
project` does in a git worktree, from the CLI and from a desktop-app worktree session, and correct
`/minnel:doctor`'s update advice and the plugin doc's worktree paragraph to match. Second, ship an
optional `PostToolUse` check hook that runs a command the project declares, so §7's "prompted by
the `PostToolUse` test hook" names something Minnel provides. A minor release: one `feat`, one
`fix`.

## Out of scope
- The Unscheduled item (`docs/plugin.md`'s has-run paragraph in `guard-changes.md`) and
  everything under Later.
- A path filter for the check hook (run only when certain files change). A project that wants
  one writes it into its command.
- `/minnel:doctor` reporting whether a check command is set.
- Cutting 0.14.0. The maintainer cuts releases.

---

## Stage 1 — test project-scope updates in worktrees   [current]
No repository edits: this stage produces the facts Stage 2 writes down.
- [ ] Back up `~/.claude/plugins/installed_plugins.json`. Use the real config (a session start
      needs a login), with a scratch plugin from a local `directory` marketplace, so Minnel's own
      entries are never the subject
- [ ] A scratch repository installs the scratch plugin at project scope (version 0.1.0); a CLI
      `git worktree add` worktree gets its own entry at its first session (recheck the 0.13.0
      observation); raise the plugin to 0.2.0 and refresh the marketplace
- [ ] Case A: `claude plugin update <id> --scope project` run in the worktree. Which entries move:
      the worktree's, the main checkout's, both?
- [ ] Case B: the same run in the main checkout, with the worktree's entry still behind
- [ ] Case C: a stale entry for a removed worktree beside the live ones. Does an update or
      uninstall act on it, as `doctor.sh`'s stale-entry warning says it can?
- [ ] Case D: a desktop-app worktree session on the scratch repository (started from this
      session, in its own `.claude/worktrees/` worktree). Does it get an entry, under which path,
      and does Case A's result hold there?
- [ ] Remove the scratch entries and marketplace with `jq` and the CLI; diff the file against
      the backup for Minnel's entries
- Acceptance: each case records the entries (scope, version, project path) before and after,
  with the Claude Code version; Minnel's entries match the backup; findings go in Deviations.

## Stage 2 — correct the update advice   [ ]
- [ ] Rewrite `doctor.sh`'s behind-the-latest advice (lines 93-94) to the command that moves the
      entry it reports, run where it must run; correct the stale-entry warning (lines 81-83) if
      Case C contradicts it — files: `plugin/scripts/doctor.sh`, its `guards.sh` cases
- [ ] Rewrite `docs/plugin.md`'s worktree paragraph as tested fact, CLI and desktop app, with the
      version; drop the hedge; check the update paragraph above the steps and `/minnel:doctor`'s
      item still agree — files: `docs/plugin.md`, `plugin/skills/doctor/SKILL.md` if it repeats it
- [ ] `git grep` the old advice ("can act on", "--scope project in") and fix every copy
- [ ] CHANGELOG `Fixed` line; delete the backlog item
- Acceptance: all-awks passes, with a doctor case failing when the advice reverts; `sh -n` is
  clean; both plugin validations pass; `zensical build --strict` is clean.

## Stage 3 — the `PostToolUse` check hook   [ ]
- [ ] `plugin/scripts/check-hook.sh`, POSIX sh. It reads the command from `MINNEL_CHECK_COMMAND`
      (set under `env` in `.claude/settings.json`, as the guards' settings are) and does nothing
      when it is unset. It runs the command with `sh -c` in the root:
      - the edited file's checkout when it shares `$CLAUDE_PROJECT_DIR`'s `--git-common-dir`
        (a worktree session), else `$CLAUDE_PROJECT_DIR`; an edit to a file outside the
        project runs nothing
      - on failure, exit 2 with the command, its exit status and the last 30 lines of its output
        on stderr, which Claude sees beside the tool result
      - on the first pass after a failure, exit 0 with `additionalContext` saying the check
        passes again, a green checkpoint to commit at; every other pass is silent. The failure
        mark is a file under the checkout's own git directory (`git rev-parse --git-path`), so
        worktrees keep their own; outside git there is no mark and passes are silent
      - synchronous, so the result arrives with the edit; the docs say to keep the command quick
        (an async hook's result arrives a turn late and can't report beside the edit)
- [ ] Wire it in `plugin/hooks/hooks.json` under `PostToolUse`, matcher `Write|Edit|MultiEdit`
      as the test-directory guard's; update the file's description
- [ ] `guards.sh` cases: unset does nothing; a pass is silent; a failure exits 2 with the
      output's tail; the pass after a failure reports once; a worktree runs in the worktree; an
      edit in an unrelated repository runs nothing; a project outside git runs in the project
- [ ] Appendix C: a paragraph on copying and wiring it without the plugin, as for
      `plan-recovery.sh`; the settings excerpt's `format-and-test.sh` becomes this hook
- [ ] Prose: §6's `PostToolUse` tier and §7's green-checkpoint line name the hook and what
      prompts the commit; `docs/plugin.md`'s "What else is active" list, settings and tree; the
      has-run paragraph (new in 0.14.0, a starting point); `plugin/README.md`; the descriptions in
      `plugin.json` and `marketplace.json` if they list the hooks
- [ ] `/minnel:scaffold` offers the test command it found as the check command and writes
      `MINNEL_CHECK_COMMAND` under `env` on a yes — files: `plugin/skills/scaffold/SKILL.md`
- [ ] CHANGELOG `Added` line; delete the backlog item
- Acceptance: all-awks passes, each behaviour's case failing with it removed (the root switch's
  three mutations as `.claude/rules/plugin-scripts.md` says); `sh -n` is clean; validations pass;
  `zensical build --strict` is clean; a live `claude -p --plugin-dir plugin` run in a scratch
  project with a failing check shows Claude the failure, then the green line after a fix
  (recorded in Deviations).

## Stage 4 — review and PR   [ ]
- [ ] `minnel:code-reviewer` on the branch diff, findings fixed, Definition of Done walked
- [ ] Push `feat/release-0.14.0` and open a PR against `main` (stacked on #66 until it merges)
- Acceptance: no Critical finding outstanding; every DoD item has its evidence.

---

## Deviations

## Decisions
- 2026-12-02 — the check command lives in `MINNEL_CHECK_COMMAND` under `env` — because the
  guards' settings already work that way, so a project has one place for Minnel's settings.
- 2026-12-02 — the check hook reports a pass only after a failure — because a line on every
  passing edit would nudge a commit after each one and fill the context; §7 asks for a commit at
  a green checkpoint, which is the return to green.
