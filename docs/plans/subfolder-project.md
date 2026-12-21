# Plan: Find a project that is a subfolder of its repository   (approved 2026-12-22)

**Status:** in progress — Stage 2 of 2

## Goal
With Minnel's files in `repo/app/`, a session started in `repo/app` gets nothing from them: the
plan-recovery hook is silent, `/minnel:doctor` reports the Definition of Done as not found, and the
retro's audit lists none of the project's files. All three scripts switch their root to the
repository's top. After this, a project in a subfolder is found, and every other session
sees what it sees today.

Why not copy `check-hook.sh`, which always uses the folder Claude started in: someone who starts
Claude in `repo/src`, a plain source folder, gets the repository's plan now and would lose it.

## Design
The checkout is chosen as before, with the worktree and unrelated-repository rules. Inside it, start
at the session's folder and go up. The first folder holding `.claude/minnel.json`,
`.claude/rules/definition-of-done.md` or `docs/backlog.md` is the project; with none, the top is.

- A subfolder project with none of the three adds a `.claude/minnel.json` holding `{}`. `CLAUDE.md`
  isn't a marker, since many source folders have one, nor is `.claude/`, which Claude Code creates
  to save a permission.
- `plan-recovery.sh` names the project's folder in its lines when the session's `cwd` is elsewhere,
  as after entering a worktree.
- `doctor.sh` uses the project folder for the Definition of Done, paths file and agent memory, and
  the folder the session started in for installs. It looks for `CLAUDE.md` headings, the working
  agreement and agents in every folder up to the top, since those load.
- `config-audit.sh` takes the new root and changes nothing else.

What Claude Code 2.1.354 does, checked in live runs unless marked: `CLAUDE_PROJECT_DIR` is the
folder the session started in. Entering a worktree mid-session moves only `cwd` (hooks docs).
`claude -w` from a subfolder starts at the new worktree's top, so the subfolder is lost.
`CLAUDE.md`, `.claude/rules/` and `.claude/agents/` load from the start folder and its parents. A
project-scope install records the folder it was run in.

Out of scope: `claude -w` from a subfolder (documented as a limit), `check-hook.sh` and the guards,
several projects in one session, a release.

## Stage 1 — the root in all three scripts   [done]
Suggested model: Opus 5.6 (a judgement: shell path handling, with quiet ways to be wrong).
- [x] The project's folder found in a subfolder — files: `plugin/scripts/plan-recovery.sh`,
      `plugin/scripts/doctor.sh`, `plugin/scripts/config-audit.sh`
- [x] Cases for each script: started in the subfolder and below it, the nearest of two, each marker
      alone, a plain subfolder, a worktree, an unrelated `cwd`, a path with a space; for the doctor
      also installs, and headings, rules and agents in a parent — files:
      `plugin/scripts/tests/guards.sh`
- Acceptance: existing cases pass unedited; in this repository all three scripts print what `main`'s
  do; each new behaviour has a mutant that fails a case.

## Stage 2 — docs, live run and review   [current]
Suggested model: Sonnet 5.6 for the docs, Opus 5.6 for the live run (a judgement).
- [x] `docs/plugin.md`, `.claude/rules/plugin-scripts.md` and the changelog
- [x] Live CLI run on a throwaway monorepo: started in the subfolder, below it and in a plain folder
      beside it; after entering a worktree and compacting; `/minnel:doctor`
- [ ] `/minnel:premerge` at thorough depth

## Deviations
- 2026-12-22, Stage 1 — `config-audit.sh` has the same fault and the backlog didn't name it, so it
  is included. Effort is M, not the backlog's L.
- 2026-12-22, Stage 1 — one report changes outside a subfolder project: a session started in a
  plain subfolder no longer counts a project-scope install made at the top, since Claude Code
  doesn't load it there. The doctor used to report it as active.
- 2026-12-22, Stage 1 — mutants, with `mutate.sh`: 51 run, 48 caught.
  - `find_sub`, the same six in each script, all caught: the return, each of the three markers,
    the step up to the parent, the prefix.
  - `plan-recovery.sh`, 10 of 12 more caught: the common-dir switch (removed, always true), the
    test for naming the folder (each half, and off), and the name in each of the five lines.
    Survived, with no change in output possible: `[ -n "$ROOT_COMMON" ]` (a `cwd` with a checkout
    has a common dir, which never equals an empty one) and `[ -n "$CWD_TOP" ]` before the second
    `--show-prefix` (it only saves a git call).
  - `config-audit.sh`, both others caught: the common-dir switch, unconditional and off.
  - `doctor.sh`, 18 of 19 more caught: the switch (both ways), the start folder, the walk up
    (stopped, and jumping to the top), the project-folder line (off, and always on), the main
    checkout's subfolder, the worktree entry, project and local scope matching (each way), agents
    in the home folder, headings and rules above the project, the nearest rule, the Definition of
    Done above. A local-scope install in a project that isn't a repository survived at first; it
    has a case now and is caught. Not caught but timed out: the start folder set to the project's
    own path, which loops for ever because that path is outside a worktree's checkout.
  - No mutant: `IFS=` and `-r` in the doctor's three folder loops, and `[ -n "$root_common" ]` in
    the doctor and the audit. Nothing claims them; they guard odd folder names and an empty match.
- 2026-12-22, Stage 1 — in this repository all three scripts print what `main`'s do (this commit).
- 2026-12-22, Stage 2 — checks on this commit's tree: `guards.sh` 472 ok and `commit-msg.sh` 55 ok
  under each of awk, mawk and gawk, no failures or skips (the runs `all-awks.sh` makes, side by
  side); `claude plugin validate plugin` and `claude plugin validate .` pass with no warnings;
  `uv run zensical build --strict` finds no issues.
- 2026-12-22, Stage 2 — live run, Claude Code 2.1.354, CLI, `--plugin-dir`, in a throwaway
  monorepo: started in `app/`, the paths and plan lines arrive without the folder's name; in
  `app/src`, both name `app/`; in `src/z`, the top's plan arrives; after entering a worktree and
  compacting, the lines name `app/`; `/minnel:doctor` reports the project folder, the paths file
  and the Definition of Done. Run before the last case was added; the scripts haven't changed since
  except for `IFS=` in the doctor's loops, which the suites cover. Not run in the desktop app: the
  output is for Claude, not the user.

## Decisions
- 2026-12-22 — a marker file decides the folder, not the folder Claude started in — because a
  session started in a plain source folder has to keep finding the repository's plan.

## Corrections
- (none yet)
