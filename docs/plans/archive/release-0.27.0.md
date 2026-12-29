# Plan: 0.27.0   (approved 2026-12-29)

**Status:** done (2026-12-29) — `test-writer` can write tests kept beside their source, and the
doctor gives a command that works when another entry is in an update's way. No stage was cut. Merged
in #131, not released yet.

## Goal
Ship the backlog's two 0.27.0 items. First, the `test-writer` guard accepts a test file by its name
as well as by its folder, so the agent works in a Go, colocated TypeScript, Swift or flat Python
project. Second, `docs/plugin.md` and `/minnel:doctor` say what a project-scope update moves on
current Claude Code, and the doctor gives commands that clear its warning. A minor release: one
`feat`, one `fix`.

## Out of scope
- A setting for test paths. Names cover the layouts seen so far; add one when a project needs it.
- Rust's inline `#[cfg(test)]` modules: they sit in production files, which the agent must not edit.
- Files written through `Bash`, which the guard has never covered.
- The `commit-msg.sh` prompt and the stated-goal item. They stay in the backlog.
- Cutting 0.27.0. The maintainer cuts releases.

## Design

### The guard
The agent's file is allowed when it is inside the project, by the existing rules, and either:

- a folder in its path is `test/`, `tests/`, `__tests__/`, `spec/` or `specs/`, as now, or has a
  name ending in `Tests` (Swift's `Tests/`, Xcode's `AppTests/`, .NET's `App.Tests/`); or
- its name is one a test runner collects by default: `*_test.go`; `test_*.py`, `*_test.py` or
  `conftest.py`; `*.test.*` or `*.spec.*` ending in `js`, `jsx`, `ts`, `tsx`, `mjs`, `cjs`, `mts` or
  `cts`.

The name is taken from the path the guard has already checked, never from the raw input, so
`/tmp/a_test.go` and `tests/../a_test.go` stay blocked.

### The project-scope update
Seen on Claude Code 2.1.358 (2026-12-29), with scratch plugins in a separate `CLAUDE_CONFIG_DIR`,
in a repository with one worktree:

| Case | What moved |
|---|---|
| `update --scope project`, main checkout's entry listed first | the main checkout's, from either |
| `update --scope project`, worktree's entry listed first | the worktree's, from either |
| the same, run again | nothing: "already at the latest version" |
| the same, with no `--scope` | the worktree's |
| the same, with the worktree's folder deleted | the main checkout's |
| `install --scope project` in the main checkout | nothing: "already installed" |
| `uninstall --scope project` | removes the entry of the folder it is run in |
| `uninstall --keep-data` in the worktree, then `update` in the main one | the main checkout's |

So an update moves the first entry listed for the repository whose folder exists.
`claude plugin list --json` keeps that order, so the doctor can tell when another entry is in the
way. Stage 2 probed further, the same way:

| Case | Result |
|---|---|
| an entry for another folder or the top, before a subfolder project's | the update moves that one |
| an unrelated repository's entry listed first | the update moves the project's own |
| `uninstall --keep-data`, then `install`, in the blocked folder | only its own entry moves |
| the settings file after that | same content, keys in another order |
| a worktree's tracked settings restored after `uninstall` there | the entry doesn't come back |
| `update --scope user` | the user-scope entry only |
| `update --scope local`, a worktree's local entry listed first | the worktree's |

---

## Stage 1 — the guard   [done]
Suggested model: Opus 5.6 (a judgement: it widens what a guard allows). Sonnet 5.6 would do if the
patterns above are taken as they stand.
- [x] Cases first, through `minnel:test-writer`: each name and folder pattern; near misses that stay
      blocked (`contest.py`, `latest.ts`, `a_test.go.txt`, `src/contests/a.py`); each name outside
      the project, behind `..`, in an unrelated repository and in a worktree. The `Tests/` case
      changes from blocked to allowed — files: `plugin/scripts/tests/guards.sh`
- [x] The two rules, and a message that names them — files: `plugin/scripts/tests-dir-guard.sh`
- [x] The agent's constraint: "Only create or edit test files", with where they may be — files:
      `plugin/agents/test-writer.md`, `docs/appendices/subagents.md`
- [x] The places `.claude/rules/guard-changes.md` lists for this guard, and the changelog — files:
      `docs/methodology.md` (§4, §6), `docs/plugin.md`, `plugin/README.md`,
      `plugin/hooks/hooks.json`, `CHANGELOG.md`
- Acceptance: the four files probed on 2026-12-29 (`pkg/a_test.go`, `src/a.test.ts`,
  `Tests/AppTests/a.swift`, `test_slug.py`) are allowed; every other existing case passes unedited;
  each pattern has a mutant that fails a case.

## Stage 2 — the project-scope update   [done]
Suggested model: Opus 5.6 (a judgement: shell path handling, and advice that edits a user's
settings).
- [x] Two more probes in a separate `CLAUDE_CONFIG_DIR`: a project in a subfolder of its repository,
      and a worktree whose `.claude/settings.json` is tracked, where `git restore` should bring the
      file back without the entry returning. Record both here
- [x] When the main checkout's entry is behind and another entry of the repository is listed before
      it, the doctor names that entry's folder and gives one command for the main checkout: refresh
      the marketplace, uninstall with `--keep-data`, install. Otherwise its advice stays as it
      is — files: `plugin/scripts/doctor.sh`
- [x] Correct "neither a project-scope nor a user-scope update moves it", in the script's comment,
      its output and the doc, with the version and date tested — files: `plugin/scripts/doctor.sh`,
      `docs/plugin.md`
- [x] Cases: worktree's entry first and last, run from each checkout; a first entry whose folder is
      gone; a first entry from an unrelated repository; a subfolder project; a folder with a
      space — files: `plugin/scripts/tests/guards.sh`
- [x] The changelog — files: `CHANGELOG.md`
- Acceptance: in a scratch repository with the worktree's entry first, following the doctor's
  commands word for word clears its warning; with the main checkout's entry first, its output is
  what `main`'s is, apart from the corrected sentence.

## Stage 3 — live run and review   [done]
Suggested model: Opus 5.6 for the live run (a judgement); the reviewer keeps the project's rules.
- [x] Live CLI run with `--plugin-dir`: `test-writer` writes a colocated test in a throwaway Go or
      Python project, and is still blocked from a production file, with the new message
- [x] Mutants for each new behaviour, and `mutate.sh --added` on both scripts, listed under
      Deviations with a reason for each survivor
- [x] `all-awks.sh`, both plugin validations and the strict site build, recorded with their commit
- [x] `/minnel:premerge` at thorough depth, since the branch changes a guard
- [x] Delete both items from the backlog's 0.27.0 group, and the heading with them
- Acceptance: every Definition of Done item holds, with no Critical finding outstanding.

---

## Deviations
- 2026-12-29, Stage 1 — `minnel:test-writer` wrote the cases before the script changed: 27 failed,
  each "want 0, got 2". It pointed out that `*` in a shell pattern crosses `/`, so a folder named
  `test_helpers/` could count as a test's name. The script matches the last part of the path only,
  and a case pins it.
- 2026-12-29, Stage 1 — mutants of `tests-dir-guard.sh`, with `mutate.sh`: 37 run, 34 caught.
  - The `Tests` folder rule, 5, all caught: removed, whole name only, no slash, lower case, upper
    case.
  - Go and Python names, 10: each of the four removed, and each loosened. `*test.go` survived.
  - JavaScript and TypeScript names, 20: each extension class narrowed, for `.test.` and `.spec.`,
    and each `[jt]s` pattern loosened. `*spec.[jt]s` and `*.spec.*` survived.
  - The name's source, 2, both caught: taken from the raw input, and the whole path.
  - `latest.go`, `aspec.ts` and `a.spec.md` now have cases, and the three survivors are caught.
- 2026-12-29, Stage 1 — `mutate.sh --added`, 7 lines: 6 caught. The block message survived, since
  the suite's `check` drops standard error; Stage 3's live run reads it.
- 2026-12-29, Stage 1 — checks on this commit's tree: `all-awks.sh` passes, 740 cases under each of
  awk, mawk and gawk; `claude plugin validate plugin` and `claude plugin validate .` pass;
  `uv run zensical build --strict` finds no issues. The consistency hook wasn't checked: its run
  had no input (see Corrections).
- 2026-12-29, Stage 2 — `minnel:test-writer` wrote the cases before the script changed: 19 failed,
  all for the missing behaviour. One fixture was wrong (a worktree whose branch name would hold a
  space, which git refuses) and was corrected.
- 2026-12-29, Stage 2 — walkthrough on the real CLI, 2.1.358, in a separate `CLAUDE_CONFIG_DIR`:
  with a worktree's entry first, and with another subfolder project's first, the doctor's command
  run word for word moved the blocked entry, left the other, and cleared the warning. With the main
  checkout's entry first, its output matched `main`'s apart from the corrected sentence.
- 2026-12-29, Stage 2 — mutants of `doctor.sh`, with `mutate.sh`: 12 run, 10 caught. `in_front`, 7,
  all caught: outside git, the id, the scope, the repository, a path through a symlink, the
  comparison with the main checkout, and stopping at the first match. The advice, 5: the project
  scope test and the marketplace's name survived; the skip past the old advice, the folder to run
  in and the folder in front were caught. `mutate.sh --added`, 24 lines: 23 caught; the line saying
  what worktree sessions load survived. All three survivors have cases now and are caught.
- 2026-12-29, Stage 2 — checks on this commit's tree: `all-awks.sh` passes, 779 cases under each of
  awk, mawk and gawk; `claude plugin validate plugin` and `claude plugin validate .` pass;
  `uv run zensical build --strict` finds no issues. The consistency hook wasn't checked: its run
  had no input (see Corrections).
- 2026-12-29, Stage 3 — live run, Claude Code 2.1.358, CLI, `--plugin-dir`, headless, in two
  throwaway projects. `minnel:test-writer` wrote `test_slug.py` beside `slug.py`, and its 8 tests
  pass; it wrote `pkg/add_test.go`, which wasn't run, since Go isn't installed here. One `Edit` of
  `slug.py` and one `Write` of `pkg/helper.go` were refused, and the agent got the new message.
  Not run in the desktop app: the message is for the agent, not the user.
- 2026-12-29 — review: thorough, b696cd2..08b0f96, 247 s, 109,809 tokens, about $1.00 on Opus 5.6,
  2 Warnings, 7 Suggestions; `/code-review high` ran first, in the main conversation, so it has no
  separate duration or tokens
  - Warning · plugin/scripts/doctor.sh · local-scope update advice can fail the same way
  - Warning · plugin/scripts/doctor.sh · no case covers resetting `front` for each entry
  - Suggestion · plugin/scripts/doctor.sh · the advice doesn't say the reinstall reorders settings
  - Suggestion · docs/plugin.md · `*.test.*` reads wider than the guard's pattern
  - Suggestion · docs/plugin.md · production folders ending in `Tests` get through, unsaid
  - Suggestion · .claude/rules/definition-of-done.md · the release step leaves out the reinstall
  - Suggestion · docs/plugin.md · doesn't say the warning can return next release
  - Suggestion · plugin/scripts/tests-dir-guard.sh · a subfolder project isn't confined to it
  - Suggestion · .claude/rules/guard-changes.md · says the docs list only directories
- 2026-12-29, Stage 3 — the local-scope and subfolder findings predate the branch and went to the
  backlog; the rest are fixed. Four mutants survived before the fixes and are caught by new cases:
  the `front` reset, `*.test.*s`, `*.spec.*s` and `*_test.py*`. `mutate.sh --added` on the doctor's
  2 new lines: both caught.
- 2026-12-29, Stage 3 — checks on the fixes' tree: `all-awks.sh` passes, 789 cases under each of
  awk, mawk and gawk; `claude plugin validate plugin` and `claude plugin validate .` pass;
  `uv run zensical build --strict` finds no issues. The consistency hook wasn't checked: its run
  had no input (see Corrections).
- 2026-12-29 — review: thorough re-run, 08b0f96..9c666c8, 228 s, 102,161 tokens, about $0.88 on
  Opus 5.6, 1 Warning, 2 Suggestions; `/code-review high` ran first, in the main conversation
  - Warning · plugin/scripts/tests-dir-guard.sh · the reworded block message had no live run
  - Suggestion · plugin/scripts/tests/guards.sh · eight loosened name patterns survive
  - Suggestion · docs/backlog.md · the local-scope item leaves out the folder comparison
- 2026-12-29, Stage 3 — all three are fixed. Live run of the new message, Claude Code 2.1.358, CLI,
  `--plugin-dir`, headless: `minnel:test-writer`'s one `Write` of `helper.py` was refused, the agent
  got the message whole, and the project was unchanged. The eight mutants have cases and are caught.
  `mutate.sh --added` on the guard's changed line: it survives, since the suite's `check` drops
  standard error; the live run reads it.
- 2026-12-29, Stage 3 — `/minnel:accept` found that the Definition of Done asks for a subfolder case
  and this guard had none. Five cases now cover a subfolder project, in the main checkout and in a
  worktree. They leave out a test elsewhere in the repository, which the backlog item covers.
- 2026-12-29, Stage 3 — checks on this commit's tree: `all-awks.sh` passes, 802 cases under each of
  awk, mawk and gawk; `claude plugin validate plugin` and `claude plugin validate .` pass;
  `uv run zensical build --strict` finds no issues. The consistency hook wasn't checked: its run
  had no input (see Corrections).

## Decisions
- 2026-12-29 — file names decide, not a setting — because a newcomer meets the block before they
  would find a setting, and a runner's default names are already a convention.
- 2026-12-29 — accept that a production file named like a test (`test_utils.py`) gets through —
  because the guard catches slips, and the agent is still told not to change production code.
- 2026-12-29 — the doctor advises `uninstall` over editing `installed_plugins.json` by hand —
  because it is a supported command.
- 2026-12-29, Stage 2 — the reinstall runs in the blocked folder, not in the folder of the entry in
  front as first planned — because that entry can be another project's real install, and removing a
  worktree's edits its tracked settings. The entry in front stays, so the warning can return with
  the next release, with the same fix.
- 2026-12-29, Stage 2 — local scope is left alone. The probe shows the same rule there, but the plan
  covers project scope.

## Corrections
- 2026-12-29 — recorded "the consistency hook is clean" four times from runs with no input, which
  check nothing and exit 0. Run on each changed file, it flags a stale "Last updated" date in
  `docs/plugin.md` and a 101-column line in this plan; both reached main in the merge.
  250b720 fixes both, and the hook, given each file, now passes on every file the branch changed.
- 2026-12-29 — the first walkthrough of the doctor's advice also checked nothing, since its stub
  manifest was one the doctor couldn't read; it was rerun once the install line had to appear.
- 2026-12-29 — undelegated: wrote the guard's five subfolder cases; minnel:test-writer
- 2026-12-29 — retro: 1 escaped of 3 fixes since 1a70363; cedf7cf repaired ede6a38, whose account of
  what a project-scope update moves doesn't hold on Claude Code 2.1.358
