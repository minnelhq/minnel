# Plan: 0.14.0   (approved 2026-12-02)

**Status:** done (2026-12-02) — the doctor's worktree advice is fixed, and the check hook and the
update notice shipped. The update notice joined after Stage 3, and the Definition of Done's
Plugin item was tightened during review.

## Goal
Ship the backlog's two 0.14.0 items. First, find by test what `claude plugin update --scope
project` does in a git worktree, from the CLI and from a desktop-app worktree session, and correct
`/minnel:doctor`'s update advice and the plugin doc's worktree paragraph to match. Second, ship an
optional `PostToolUse` check hook that runs a command the project declares, so §7's "prompted by
the `PostToolUse` test hook" names something Minnel provides. Third, added after Stage 3: a
notice at session start when a newer Minnel release is out. A minor release: two `feat`, one
`fix`.

## Out of scope
- The Unscheduled item (`docs/plugin.md`'s has-run paragraph in `guard-changes.md`) and
  everything under Later.
- A path filter for the check hook (run only when certain files change). A project that wants
  one writes it into its command.
- `/minnel:doctor` reporting whether a check command is set.
- Cutting 0.14.0. The maintainer cuts releases.

---

## Stage 1 — test project-scope updates in worktrees   [done]
No repository edits: this stage produces the facts Stage 2 writes down.
- [x] Back up `~/.claude/plugins/installed_plugins.json`. Use the real config (a session start
      needs a login), with a scratch plugin from a local `directory` marketplace, so Minnel's own
      entries are never the subject
- [x] A scratch repository installs the scratch plugin at project scope (version 0.1.0); a CLI
      `git worktree add` worktree gets its own entry at its first session (recheck the 0.13.0
      observation); raise the plugin to 0.2.0 and refresh the marketplace
- [x] Case A: `claude plugin update <id> --scope project` run in the worktree. Which entries move:
      the worktree's, the main checkout's, both?
- [x] Case B: the same run in the main checkout, with the worktree's entry still behind
- [x] Case C: a stale entry for a removed worktree beside the live ones. Does an update or
      uninstall act on it, as `doctor.sh`'s stale-entry warning says it can?
- [x] Case D: a desktop-app worktree session on the scratch repository (started from this
      session, in its own `.claude/worktrees/` worktree). Does it get an entry, under which path,
      and does Case A's result hold there?
- [x] Remove the scratch entries and marketplace with `jq` and the CLI; diff the file against
      the backup for Minnel's entries
- Acceptance: each case records the entries (scope, version, project path) before and after,
  with the Claude Code version; Minnel's entries match the backup; findings go in Deviations.

## Stage 2 — correct the update advice   [done]
- [x] Rewrite `doctor.sh`'s behind-the-latest advice (lines 93-94) to the command that moves the
      entry it reports, run where it must run; correct the stale-entry warning (lines 81-83) if
      Case C contradicts it — files: `plugin/scripts/doctor.sh`, its `guards.sh` cases
- [x] Rewrite `docs/plugin.md`'s worktree paragraph as tested fact, CLI and desktop app, with the
      version; drop the hedge; check the update paragraph above the steps and `/minnel:doctor`'s
      item still agree — files: `docs/plugin.md`, `plugin/skills/doctor/SKILL.md` if it repeats it
- [x] `git grep` the old advice ("can act on", "--scope project in") and fix every copy
- [x] CHANGELOG `Fixed` line; delete the backlog item
- Acceptance: all-awks passes, with a doctor case failing when the advice reverts; `sh -n` is
  clean; both plugin validations pass; `zensical build --strict` is clean.

## Stage 3 — the `PostToolUse` check hook   [done]
- [x] `plugin/scripts/check-hook.sh`, POSIX sh. It reads the command from `MINNEL_CHECK_COMMAND`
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
- [x] Wire it in `plugin/hooks/hooks.json` under `PostToolUse`, matcher `Write|Edit|MultiEdit`
      as the test-directory guard's; update the file's description
- [x] `guards.sh` cases: unset does nothing; a pass is silent; a failure exits 2 with the
      output's tail; the pass after a failure reports once; a worktree runs in the worktree; an
      edit in an unrelated repository runs nothing; a project outside git runs in the project
- [x] Appendix C: a paragraph on copying and wiring it without the plugin, as for
      `plan-recovery.sh`; the settings excerpt's `format-and-test.sh` becomes this hook
- [x] Prose: §6's `PostToolUse` tier and §7's green-checkpoint line name the hook and what
      prompts the commit; `docs/plugin.md`'s "What else is active" list, settings and tree; the
      has-run paragraph (new in 0.14.0, a starting point); `plugin/README.md`; the descriptions in
      `plugin.json` and `marketplace.json` if they list the hooks
- [x] `/minnel:scaffold` offers the test command it found as the check command and writes
      `MINNEL_CHECK_COMMAND` under `env` on a yes — files: `plugin/skills/scaffold/SKILL.md`
- [x] CHANGELOG `Added` line; delete the backlog item
- Acceptance: all-awks passes, each behaviour's case failing with it removed (the root switch's
  three mutations as `.claude/rules/plugin-scripts.md` says); `sh -n` is clean; validations pass;
  `zensical build --strict` is clean; a live `claude -p --plugin-dir plugin` run in a scratch
  project with a failing check shows Claude the failure, then the green line after a fix
  (recorded in Deviations).

## Stage 4 — an update notice at session start   [done]
Added after Stage 3 at the maintainer's request (see Decisions).
- [x] Confirm where a `SessionStart` hook's output reaches the user: CLI and desktop app
- [x] `plugin/scripts/update-check.sh`, POSIX sh, on `SessionStart` (startup): compares the
      loaded copy's `plugin.json` version with the latest `v*` tag of its `repository`, read from
      a cache in `${CLAUDE_PLUGIN_DATA}`. A cache older than a day is refreshed in the
      background with `git ls-remote`, so session start never waits on the network; offline, or
      without jq or a data folder, it says nothing. When a newer release exists, a
      `systemMessage` names it and points to `/minnel:doctor` for the update commands; in the
      desktop app, which doesn't show that, `additionalContext` asks Claude to pass it on once.
      `MINNEL_UPDATE_CHECK=off` turns it off; `MINNEL_LATEST_VERSION` skips the lookup, as in
      the doctor
- [x] Wire it in `hooks.json`; declare `github.com` in `plugin.json`'s `network.hosts`, which
      the doctor's lookup already needed
- [x] `guards.sh` cases: off; newer, same and older versions compared as numbers; the desktop
      context; a fresh cache used without a lookup; a stale cache refreshed in the background
      without the hook waiting; no data folder
- [x] `docs/plugin.md` (what's active, the update section, the tree, the has-run paragraph),
      both READMEs, the manifests' descriptions; CHANGELOG `Added` line
- Acceptance: all-awks passes, each behaviour's case failing with it removed; `sh -n` is clean;
  validations pass; `zensical build --strict` is clean; a live session with a raised latest
  version shows the notice.

## Stage 5 — review and PR   [done]
- [x] `minnel:code-reviewer` on the branch diff (Stages 1 to 3)
- [x] Fix its findings
- [x] Re-run it on the new commits as its description says, and fix its findings (six runs in
      all; the last found no Warning)
- [x] Definition of Done walked (348 cases under three awks, both validations, zensical, `sh -n`)
- [x] Push `feat/release-0.14.0` and open a PR against `main` (stacked on #66 until it merges;
      merged as #67)
- Acceptance: no Critical finding outstanding; every DoD item has its evidence.

---

## Deviations
- 2026-12-02, Stage 1 — results on Claude Code 2.1.332. Scratch plugins only: one from a local
  `directory` marketplace, and one whose source is a `file://` git URL with a skill that names its
  version, since a directory marketplace loads skills from the source folder and can't show which
  cached version loads. CLI worktrees came from `git worktree add`; desktop worktree sessions ran
  in a scratch repository outside the session sandbox, as the app refuses one under it, and the
  maintainer started them: the app wouldn't start one from this session in a repository it had no
  session record for.
  - A worktree gets a project-scope entry of its own at its first session (interactive or `-p`,
    CLI or desktop) only when the plugin also has a user-scope install, and the entry takes the
    user-scope version. Without one, no entry appeared and the plugin still loaded. The 0.13.0
    note had a user-scope install present, which is why it saw an entry.
  - What a worktree session loads: in the CLI, the main checkout's project-scope version (main
    checkout 0.3.0, user scope 0.2.0, the worktree's entry 0.1.0: it loaded 0.3.0). In a desktop
    worktree session, the user-scope version when there is one (main checkout 0.5.0, user scope
    and the worktree's entry 0.2.0: it loaded 0.2.0; with user scope raised to 0.5.0 by
    `claude plugin update --scope user`, which left the worktree's entry on 0.2.0,
    `/reload-plugins` gave 0.5.0), else the main checkout's (a new desktop worktree with no
    user-scope install loaded the main checkout's 0.6.0). A worktree's own entry decides nothing
    in either.
  - `claude plugin update <id> --scope project` moves the main checkout's entry and no other, run
    in the main checkout, a CLI worktree or a desktop worktree, with or without a worktree entry,
    and with a stale entry for a removed worktree first in the list. `uninstall --scope project`
    in the main checkout, with that stale entry first, removed the main checkout's entry only. So
    `doctor.sh`'s advice to update "in" a worktree moves the main checkout's entry, not the one it
    reported, and its stale-entry warning (an update or uninstall can act on the stale entry)
    didn't reproduce for either command. Run in a worktree, the doctor also checks the worktree's
    own entry instead of the main checkout's.
  - Clean-up: the scratch installs and marketplaces were removed with the CLI, the cache folders
    deleted, and `installed_plugins.json` and `known_marketplaces.json` match their backups.
- 2026-12-02, Stage 2 — the advice's wording stays ("--scope project in <path>"); what changed is
  which entry it names. Project-scope entries are matched against the main checkout (the first
  `git worktree list` entry), so in a worktree the advice names the main checkout's path, where
  the command works as it does anywhere in the repository. A worktree's own entry and a stale one
  are OK lines that say they decide nothing, since neither affects what loads. Local scope still
  matches the current checkout: local-scope installs in worktrees weren't tested. Five mutations
  each failed a case; all-awks ran 290 cases under awk, mawk and gawk.
- 2026-12-02, Stage 3 — 18 `guards.sh` cases; eleven mutations of `check-hook.sh` (the root
  switch's three among them) each failed one. The first set of cases let the early exit for an
  unset command go; a case for removing the setting after a failure now catches it. The live run
  (`claude -p --plugin-dir plugin`, 2.1.332, a scratch project with the command under `env`):
  a write that failed the check reached Claude as "Check failed (exit 1)" with the command's
  output and left the mark; the next write that passed got the "passes again" line. So the
  project's `env` reaches plugin hooks in a `-p` session. A first attempt wrote the file in the
  session's own scratchpad, outside the project, and the hook rightly ran nothing.
  `docs/appendices/README.md` still says the plugin ships "the Appendix C guards": true, and it
  didn't name the plan-recovery hook either, so it stays.
- 2026-12-02, Stage 4 — where a `SessionStart` hook's output lands: the CLI (Claude Code 2.1.334)
  shows a `systemMessage` to the user ("SessionStart:startup says: …"); the desktop app (7.37095.0,
  which runs Claude Code 2.1.331) shows nothing, but its `additionalContext` reaches Claude.
  Hooks see `CLAUDE_CODE_ENTRYPOINT` as `cli` (interactive), `sdk-cli` (`-p`) and
  `claude-desktop`, so the script adds the context only for the desktop app. The first version
  backgrounded a whole `&&` list, which held the hook's output open until the lookup ended; the
  "doesn't wait" case caught it, and only the redirected subshell goes to the background now.
  Thirteen mutations: twelve fail a case, one of them only after a no-repository case was added;
  dropping `+ 0` in the version comparison survives because it is equivalent (awk compares split
  fields as numbers). jq isn't checked separately: without it the version reads empty and the
  script exits. Live runs: a CLI session with `MINNEL_LATEST_VERSION=0.99.0` showed the notice,
  and a `-p` session's background lookup wrote 0.13.0 to the real data folder. Offline, the
  cached version still shows, so the step's "offline it says nothing" became "the last version
  found stands" in the docs.
- 2026-12-02, Stage 5 — the review of Stages 1 to 3 found no Critical. Fixed: the check hook
  now runs in the project's subfolder when the project is one, and skips edits outside it (W1);
  cases now tell `cwd` from the project and check the command's stderr reaches the tail (W2), and
  pin the doctor's non-git fallback and a worktree's local-scope entry (W3); the user-scope update
  that raised the desktop test's user scope is recorded, and "no update moves it" narrowed to the
  two scopes tested (W4). Taken from the suggestions: the check hook exits without jq (S1), a
  120-second `timeout` (S2), §6's `async` wording (S5), Appendix C links to the plugin doc rather
  than restating it (S6), and its matcher matches the plugin's (S7). Left as they are: parallel
  edits run the check side by side in one checkout (S3), and an edit through a symlinked folder
  runs the check where the link points (S4). Seven mutations of the fixes each fail a case; 339
  cases under each awk.
- 2026-12-02, Stage 5 — the second review (0789833 and ff8a873) found no Critical. W1: the plugin
  doc and the consistency hook's header now count four helper scripts the appendices only name.
  W2, the update notice's missing appendix paragraph, is settled in the Definition of Done itself
  (next commit). Taken from the suggestions: the timeout wording says only what the hooks reference
  supports, that Claude Code stops waiting and drops the output (S1); the fresh-cache case waits
  for a background lookup (S2); a junk-cache case pins the cache's version check (S3); the plugin
  doc says which repository's tags the notice reads (S4); and the changelog wording (S5). Left: a
  `credential.helper` guard on the lookups, moot while the repository is public, and the cosmetic
  `v` a `MINNEL_LATEST_VERSION=v0.14.0` keeps. 340 cases under each awk.
- 2026-12-02, Stage 5 — the Definition of Done's Plugin item changed on this branch, which also
  settles the second review's W2. `plugin/scripts/tests/mutate.sh` runs a fixed-string mutant
  against a copy of the plugin: on `check-hook.sh`'s jq exit it reported "caught" (about 40 s with
  the unchanged run first), on `update-check.sh`'s `GIT_TERMINAL_PROMPT=0` "survived", and an OLD
  that appears twice is refused before any suite runs. A mutant of the scaffold's `commit-msg`
  hook ran `commit-msg.sh` (about 10 s) and survived: no case checks the "no subject line"
  message, since a later check still exits 1. That gap predates this branch and is left for the
  backlog. The new live-run rule on this branch: the check hook ran live in a `-p` session (Stage
  3), the update notice in the CLI (Stage 4). The desktop app loads the installed release rather
  than this branch, so the notice's desktop path was checked with a probe hook printing the same
  JSON (Stage 4): the app showed nothing of `systemMessage` and Claude received the context.
- 2026-12-02, Stage 5 — the third review (673d5fe, 5f856dc) found no Critical. `mutate.sh` now
  builds every mutant from one copy taken at the start, so an edit during a run can't reach a
  mutant (W1); it rejects a FILE outside `plugin/` and strips a leading `./` (S1), avoids zsh's
  read-only `status` (S2), and says it has no time limit (S3). The DoD's Plugin item names
  `doctor.sh` and `update-check.sh` as scripts, counts a comment in the script and a hook's
  `hooks.json` matcher and timeout as claims, and says where a reason goes (S5); CONTRIBUTING
  gives the PR-description fallback (S6); the consistency hook's header lists the plugin-only
  scripts and the tests (S7); the commit-msg gap is in the backlog (W5). Mutants under the new
  rule, OLD → NEW in the file named (Stages 2 to 4 predate it and record counts only, W2):
  - `update-check.sh`: `k = n > m ? n : m` → `k = m`, caught by a new case (a release with more
    parts); `if mkdir -p "$DATA" 2>/dev/null && touch` → `if touch`, caught once the "no cache
    yet" case starts with no data folder.
  - `hooks/hooks.json`: `"matcher": "startup",` → `"matcher": "startup|resume|clear|compact",`
    and the check hook's `"timeout": 120` removed, each caught by a new jq case on `hooks.json`.
  - From the second review, through `mutate.sh`: `update-check.sh`'s version check on the cached
    line (`sed -n '1s/…/\1/p'` → `sed -n 1p`), caught by the junk-cache case.
  - Survivors, with their reasons (W3): `update-check.sh`'s `GIT_TERMINAL_PROMPT=0` removed
    (stops a credential prompt on the terminal if the repository ever turns private; testing it
    needs a terminal); `PLUGIN_ROOT=${CLAUDE_PLUGIN_ROOT:-…}` → `$CLAUDE_PLUGIN_ROOT`, and
    `check-hook.sh`'s `PROJECT=${CLAUDE_PROJECT_DIR:-…}` → `$CLAUDE_PROJECT_DIR` (Claude Code
    sets both for plugin hooks; the fallbacks serve a run by hand); `check-hook.sh`'s
    `"") FILE="$BASE/." ;;` → `"") exit 0 ;;` (a `Write`, `Edit` or `MultiEdit` payload always
    has `file_path`).
- 2026-12-02, Stage 5 — W4: the update notice ran live in the desktop app (7.37095.0, which runs
  Claude Code 2.1.331), from a copy of this branch's `plugin/` in a scratch directory marketplace
  with `MINNEL_LATEST_VERSION=0.99.0` under the scratch project's `env`. The first reply opened
  with "Minnel 0.99.0 is out; this session runs 0.13.0", and a log line added to the scratch copy
  showed the hook saw `CLAUDE_CODE_ENTRYPOINT=claude-desktop`. The first attempt ran the released
  0.13.0 instead: the app's log said the plugin "exists in both remote and local. Using remote.",
  so the desktop app passes its own managed copy of a plugin, synced to the account, in place of
  a local install of the same name. The scratch copy was renamed `minnel-dev` for the run, which
  is why its notice named `/minnel-dev:doctor`. In the CLI, two enabled installs named `minnel`
  ran only one's hooks; the scratch project disabled `minnel@minnel` to get past it. The scratch
  marketplace, install, cache and folders were removed afterwards.
- 2026-12-02, Stage 5 — the fourth review (b81f2a2 to 56fdd2f) found no Critical. W1 and S1: the
  `hooks.json` cases now compare the whole list of entries that run each script, so the check
  hook's matcher is pinned too. Mutants, `hooks/hooks.json`: the check hook's matcher
  `Write|Edit|MultiEdit` → `Write`, caught; `update-check.sh` added to plan-recovery's entry as
  well, caught. W2: the desktop observations name the app's Claude Code 2.1.331, not the CLI's
  2.1.334, in `update-check.sh`, the plugin doc and the Stage 4 entry. S2 to S4: the consistency
  hook's Check E header says what it compares, and the DoD and CONTRIBUTING say where a
  survivor's reason goes. S6 is a backlog item. S5, an unwrapped commit body, stays.
- 2026-12-02, Stage 5 — the fifth review (7df2981) found no Critical. W1: the `hooks.json` cases
  read one event, so a script wired into a second event went unnoticed; they now list every
  entry in every event, with the event's name. S1: plan-recovery's wiring gets the same case.
  Mutants, `hooks/hooks.json`, all caught: `check-hook.sh` added to the `PreToolUse`
  `Write|Edit|MultiEdit` entry; `update-check.sh` added to `PreCompact`; `|Write` added to
  plan-recovery's `SessionStart` matcher. The reviewer's own, also caught: the check hook's
  timeout changed to 60 or removed, and the update notice's matcher widened to `startup|resume`.
- 2026-12-02, Stage 5 — the sixth review (fe5ead2) found no Critical and no Warning. Its three
  suggestions are taken: wiring cases for bash-guard, git-guard and tests-dir-guard; one case that
  every hook is a `command` under a quoted `${CLAUDE_PLUGIN_ROOT}/scripts/`; and `wired()` reads a
  hook with no command as an empty string. Mutants, `hooks/hooks.json`, all caught: the `Bash`
  matcher → `Read`; the check hook's command without its quotes; the update notice's type →
  `prompt`. The reviewer's own, also caught: `PostToolUse` renamed to `Stop`, `PreCompact` to
  `PostCompact`, and plan-recovery's matcher narrowed to `startup|resume|clear|compact`.

## Decisions
- 2026-12-02 — the check command lives in `MINNEL_CHECK_COMMAND` under `env` — because the
  guards' settings already work that way, so a project has one place for Minnel's settings.
- 2026-12-02 — the check hook reports a pass only after a failure — because a line on every
  passing edit would nudge a commit after each one and fill the context; §7 asks for a commit at
  a green checkpoint, which is the return to green.
- 2026-12-02 — an update notice at session start joins 0.14.0 as Stage 4, after the review of
  Stages 1 to 3 had started — because the maintainer asked for it in this release. The review
  then re-runs on the new commits.
- 2026-12-02 — the update notice is plugin-only, with no appendix paragraph — because it checks
  the plugin's own version, as `/minnel:doctor` does.
- 2026-12-02 — the Definition of Done's Plugin item changes on this branch, at the maintainer's
  request: plugin-only scripts are exempt from the appendix paragraph, a behaviour is what a
  header, doc or commit message claims, mutants are checked with a shared runner and listed once,
  and a new hook gets a live run — because 0.13.0 and 0.14.0 each settled the exemption by a plan
  decision, the author and the reviewer ran the same mutants twice, and only a live run found
  where a `SessionStart` hook's output lands.
- 2026-12-02 — the notice compares the loaded copy's own version, not the install entries —
  because Stage 1 showed which entry loads differs between the CLI and the desktop app, and the
  loaded copy's `plugin.json` is right in both.

## Corrections
- 2026-12-02 — a reviewer's scratch cleanup ran `rm -rf`, which the bash guard blocked.
- 2026-12-02 — the reviewer re-ran mutants the author had already checked; the maintainer had to
  ask before the duplication came to light.
- 2026-12-02 — the long mutation run started with no time estimate and gave no progress, so the
  maintainer had to ask what was taking so long.
