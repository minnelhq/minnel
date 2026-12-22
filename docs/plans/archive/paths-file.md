# Plan: A paths file, `.claude/minnel.json`   (approved 2026-12-22)

**Status:** done (2026-12-22) — `.claude/minnel.json` names a project's paths for the hook, the
doctor, the rituals and the agents

## Goal
Let a project with its own layout name its paths once, in `.claude/minnel.json`, for the hooks, the
doctor, the rituals and the reviewer. A project on the default layout needs no file and sees no
change.

Why: Minnel finds a project's files at fixed paths or from prose in `CLAUDE.md`, which a shell hook
can't read. With another layout, plan recovery is silent, `/minnel:doctor` reports "not found"
wrongly, and rituals name files the project doesn't have. The backlog rated the value L and no
adopter has asked, so the plan stays small: five keys, no new script, no new hook event.

## Design
```json
{
  "definitionOfDone": "docs/definition-of-done.md",
  "backlog": "BACKLOG.md",
  "plans": "work/plans",
  "planPointer": "work/plans/README.md",
  "changelog": "docs/CHANGELOG.md"
}
```

- Every key is optional and relative to the project root; a missing one keeps the default.
- `plan-recovery.sh` prints one line naming the configured paths at each session start, for the
  rituals, whose fixed paths become "by default". Subagents don't get that line, so `code-reviewer`
  and `test-writer` read the file for the Definition of Done.
- Pointer precedence: `MINNEL_PLAN_POINTER`, `planPointer`, the backlog's Now section, `CLAUDE.md`.
- An absolute path, a `..` component or a character outside `[A-Za-z0-9._/ -]` is ignored in favour
  of the default, as is invalid JSON. The hook says nothing; the doctor warns.
- `MINNEL_PLAN_RECOVERY=off` silences the plan line only: the rituals still need the paths.

## Out of scope
- A key for the working agreement, the ADR folder or private notes, which `CLAUDE.md` covers.
- The `commit-msg` hook: it runs without the plugin and has its own `CHANGELOG=` setting.
- Moving the `env` settings into the file, or removing `MINNEL_PLAN_POINTER`.
- A paths file for this repository, whose layout is the default.
- Cutting a release or raising the plugin version.

---

## Stage 1 — hook and doctor   [done 2026-12-22]
Suggested model: Opus 5.6 (a judgement: shell parsing with many quiet ways to be wrong).
- [x] `plan-recovery.sh` honours `backlog`, `plans` and `planPointer`, and prints the paths line —
      files: `plugin/scripts/plan-recovery.sh`
- [x] `doctor.sh` uses `definitionOfDone` and checks the file — files: `plugin/scripts/doctor.sh`
- [x] Cases for each key, precedence, rejected values, invalid JSON, the off switch, `PreCompact`,
      a worktree, an unrelated repository and a project outside git — files:
      `plugin/scripts/tests/guards.sh`
- Acceptance: existing cases pass unedited; with no file, both scripts print what `main`'s do; each
  new behaviour has a mutant that fails a case.

## Stage 2 — rituals, agents and scaffold   [done 2026-12-22]
Suggested model: Sonnet 5.6 (a judgement: wording changes, checked by the drift check).
- [x] "By default" wording for the fixed paths in accept, plan, wrap, release, triage and retro
- [x] `code-reviewer` and `test-writer` look for `definitionOfDone` first
- [x] The scaffold writes only the non-default keys, and each template to its configured path
- [x] The appendix copies follow in the same commit
- Acceptance: the consistency hook's drift check passes, and no ritual names a fixed path that isn't
  marked as a default.

## Stage 3 — docs, live run and review   [done 2026-12-22]
Suggested model: Opus 5.6 (a judgement); the reviewer keeps the project's rules.
- [x] `docs/plugin.md`, `docs/appendices/hooks.md`, the pointer advice in `docs/methodology.md`,
      ADR 0007 and the changelog
- [x] Live CLI run on a throwaway project with a custom layout: the paths line arrives at startup
      and after `/compact`; `/minnel:accept` and `minnel:code-reviewer` read the custom Definition
      of Done
- [x] `/minnel:premerge` at thorough depth
- Acceptance: all-awks, both plugin validations and the strict site build pass; no Critical finding
  outstanding.

---

## Deviations
- 2026-12-22, Stage 1 — a value that names no folder or file below the root (`.`, `./`, empty) is
  ignored too, and a leading `./` or closing `/` is dropped.
- 2026-12-22, Stage 1 — mutants. `plan-recovery.sh`, 21: 20 caught (each part of the value rule, the
  one-object test, the `PreCompact` and off-switch lines, each part of the plans-folder match, the
  pointer precedence, the backlog key, the root in a worktree and in another repository). Survived:
  `[ -f "$PATHS" ] || return 0`, kept because it saves starting `jq` in a project with no file.
  `doctor.sh`, 17: all caught (each part of the value rule, the one-object test, `plans` as a folder
  and `backlog` as a file, the Definition of Done it names and its missing-file line, the
  unknown-key and ignored-value lines, no OK beside a WARN, silence with no file, the skip without
  `jq`), the closing-`/` one after a case was added for it.
- 2026-12-22, Stage 1 — with no paths file, both scripts printed the same as `main`'s in this
  repository.
- 2026-12-22, Stage 3 — checks on 7b164a3: `guards.sh` (409 cases) and `commit-msg.sh` (55) pass
  under awk 20200816, mawk 1.3.4 and gawk, run as the six parts of `all-awks.sh` side by side; both
  plugin validations pass without warnings; `uv run zensical build --strict` finds no issues.
- 2026-12-22, Stage 3 — live run, first half, on Claude Code 2.1.354 (CLI, `--plugin-dir`), in a
  throwaway project with its own layout: the session-start hook's output held the paths line and the
  plan line at startup and on resume.
- 2026-12-22, Stage 3 — live run, second half, same version and project, on d53714e's plugin with
  Sonnet: Claude quoted both lines at startup, and the hook printed them again on the `compact`
  start after `/compact`. `/minnel:accept` checked the change against `docs/dod.md`, failing both of
  its planted items. `minnel:code-reviewer` found `docs/dod.md` through `.claude/minnel.json` and
  reported the same two.
- 2026-12-22, Stage 3 — `/code-review high`, then `minnel:code-reviewer` on 24a0220..b429ed4:
  thorough (`effort: high`), 3 min 36 s, 126k tokens for the reviewer; the bug hunt ran in the main
  session, so its cost wasn't measured. No Critical, five Warnings, six Suggestions, all taken in
  this commit. The value rule now drops empty and `.` components and refuses a space at either end;
  the agents apply it before using a path; the docs say how to write a plan's path in the pointer,
  that a Definition of Done outside `.claude/rules/` no longer loads each session, and that a
  project in a subfolder of its repository isn't covered (now a backlog item).
- 2026-12-22, Stage 3 — checks on this commit: `guards.sh` (420) and `commit-msg.sh` (55) under the
  same three awks, both validations and the strict build pass. Mutants for the changed lines:
  `plan-recovery.sh`, 6 caught of 6 (each part of the value rule); `doctor.sh`, 7 of 7 (the same
  parts, the `planPointer` and `changelog` keys, an unknown key with a space).
- 2026-12-22, Stage 3 — re-run on b429ed4..4ae3a99, thorough (`effort: high`), 2 min 59 s, 90k
  tokens, after a second `/code-review high`. No Critical, two Warnings, one Suggestion, all taken in
  this commit: the agents' rule gains the allowed characters and the edge space, which it had left
  out, the scaffold's gains the edge space, and the cases check each fix the doctor names. No
  further re-run is due; each fix was checked against its finding.
- 2026-12-22, Stage 3 — checks on this commit: `guards.sh` (420) and `commit-msg.sh` (55) under the
  same three awks, both validations and the strict build pass. `doctor.sh` mutants, 4 of 4 caught:
  each of the three fix sentences, and "no space at either end".

## Decisions
- 2026-12-22 — a file, not more `env` settings — because Claude reads the paths as well as the
  hooks, and it doesn't see `env` values unless it runs a command. Settings that switch behaviour
  stay in `env`. ADR 0007 records it in Stage 3.

## Corrections
- 2026-12-22 — retro: 1 escaped of 4 fixes since f2730e6, up to the next plan at aa22c02;
  71b517f repairs de3e1ef's claim that Explore runs on Haiku; b7f3199, d53714e and f417e9c came
  from their branches' reviews
