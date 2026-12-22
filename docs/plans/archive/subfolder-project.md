# Plan: Find a project that is a subfolder of its repository   (approved 2026-12-22)

**Status:** done (2026-12-22) — the plan-recovery hook, the doctor and the retro's audit find
a project in a subfolder of its repository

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
- `config-audit.sh` takes the new root, and counts a path as present from the checkout's top too.
- The doctor and retro skills pass the start folder to their scripts as an argument.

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

## Stage 2 — docs, live run and review   [done]
Suggested model: Sonnet 5.6 for the docs, Opus 5.6 for the live run (a judgement).
- [x] `docs/plugin.md`, `.claude/rules/plugin-scripts.md` and the changelog
- [x] Live CLI run on a throwaway monorepo: started in the subfolder, below it and in a plain folder
      beside it; after entering a worktree and compacting; `/minnel:doctor`
- [x] `/minnel:premerge` at thorough depth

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
- 2026-12-22, Stage 2 — `/minnel:premerge`, thorough, 836e068..f7da678: `/code-review high`, run in
  the session, so with no figures of its own, then `minnel:code-reviewer` at `high`, 8 min 11 s and
  137,839 tokens. No Critical finding, four Warnings, all fixed in this commit:
  - The doctor missed a project-scope install after a `cd`, and the doctor and the audit went by the
    current folder, not the one the session started in. A command Claude runs doesn't get
    `CLAUDE_PROJECT_DIR`; only a hook does. Claude Code does fill it into a skill's text, so the
    doctor and retro skills now pass it to their scripts as an argument.
  - The audit listed a path written from the repository's top as missing. It now tries the top too.
    The match on the end of a file's path still reads only the project's files, not the whole
    repository as the review suggested: another project's `src/index.ts` would hide a missing one.
  - The doctor's `TOP_P` fallback had no case.
- 2026-12-22, Stage 2 — mutants for those fixes, 15 run, all caught. `doctor.sh`, 9: the argument
  (ignored, and used when it isn't a folder), `TOP_P`'s fallback, `.claude/CLAUDE.md` in the
  headings, a `paths:` line above the project, and again the switch (both ways), the start folder
  and the main checkout's subfolder. `config-audit.sh`, 6: `--start` (ignored, and used when it
  isn't a folder), its second `shift` dropped, the path from the top, and again the switch (both
  ways). No mutant: the audit's `${CHECKOUT:-$ROOT}`, which outside git only stops a path being
  tried from `/`.
- 2026-12-22, Stage 2 — checks on this commit's tree: `guards.sh` 489 ok and `commit-msg.sh` 55 ok
  under each of awk, mawk and gawk, no failures or skips; both `claude plugin validate` runs and
  `uv run zensical build --strict` pass; in this repository the scripts still print what `main`'s
  do.
- 2026-12-22, Stage 2 — live run of the skills, Claude Code 2.1.354, CLI, `--plugin-dir`, started in
  `app/`: `/minnel:doctor` after `cd src` and after entering a worktree, and the retro's audit. Each
  passed `app/` to its script and reported on that project, in the worktree's copy after entering
  one. The doctor ran on its own `allowed-tools` rule, with no other permission to run the script.
- 2026-12-22, Stage 2 — re-run on f7da678..7d1d002, thorough: a second `/code-review high`, then the
  reviewer at `high`, 3 min 40 s and 95,450 tokens. No Critical finding, three Warnings and three
  Suggestions, all taken in this commit. Cases for the argument winning over `CLAUDE_PROJECT_DIR`,
  for `--start` with nothing after it, and for a path from the top with the shell in another
  repository. This list's record of the `shift` mutant now names the edit that was run. The sandbox
  note in `docs/plugin.md` covers any subfolder, not only one in a worktree. The two rules files say
  that a skill's script gets the start folder as an argument. One comment line is reflowed. No
  further re-run is due; each fix was checked against its finding.
- 2026-12-22, Stage 2 — mutants for that commit, 5 run, all caught: the variable winning over the
  argument (each script), and in `config-audit.sh` the second `shift` unguarded, `shift 2`, and the
  path tried from the shell's checkout. The two `shift` ones ran with `sh` as dash: macOS's own `sh`
  carries on after a failed `shift`, so they are caught only where `sh` is dash, as in CI.
- 2026-12-22, Stage 2 — checks on this commit's tree: `guards.sh` 493 ok and `commit-msg.sh` 55 ok
  under each of awk, mawk and gawk, no failures or skips; both validations and the strict build
  pass; the scripts still print what `main`'s do here.

## Decisions
- 2026-12-22 — a marker file decides the folder, not the folder Claude started in — because a
  session started in a plain source folder has to keep finding the repository's plan.

## Corrections
- 2026-12-22 — retro: 1 escaped of 3 fixes since aa22c02; f7da678 repairs the switch to the
  repository's top in 705c3b8, b3c9647 and 73d313e; 8ab99f0 and f46f104 came from its branch's
  review
