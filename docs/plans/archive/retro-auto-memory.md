# Plan: The retro prunes Claude Code's auto memory   (approved 2026-12-15)

**Status:** done — both stages, 2026-12-15; the branch also made mutation runs faster

## Goal
`/minnel:retro` applies its prune checks to Claude Code's auto-memory folder as well as to the
rules and agent memory, and proposes each change rather than making it. §1 says so.

Why: auto memory writes notes to a folder outside the checkout
(`~/.claude/projects/<project>/memory/`, or `autoMemoryDirectory`; worktrees of one repository
share it). The first 200 lines or 25 KB of its `MEMORY.md` load in every session; topic files are
read on demand. Nothing in Minnel prunes
it: `config-audit.sh` lists `CLAUDE.md`, rules and agent memory only. Claude Code documents no
consolidation command: `/memory` toggles auto memory and opens the folder, and `/doctor
prompt-audit` doesn't cover it.

Docs checked 2026-12-15 (the memory, settings-reference, env-vars, hooks and permissions pages):
the path pattern, worktree sharing, `autoMemoryDirectory` (any settings scope, an absolute or
`~/` path), the 200-line and 25 KB load, topic files on demand, and `autoMemoryEnabled` and
`CLAUDE_CODE_DISABLE_AUTO_MEMORY`. How `<project>` is derived from the repository is not
documented, and no environment variable or hook field gives the folder.

## Out of scope
- Consolidating the reviewer's notes from review reports: no report is stored (see Decisions).
- Deriving the auto-memory folder in the script, or reading settings files for
  `autoMemoryDirectory`.
- Applying any prune automatically.
- Cutting a release or raising the plugin version.

## Models
A suggestion per stage, from what each asks for; these are judgements, not measured runs.
Reviewers keep the model the project's rules give them.

| Stage | Model | Why |
|---|---|---|
| 1 | Opus 5.5 | A plugin script with many cases to get subtly wrong. Sonnet 5.5 if the argument handling turns out trivial. |
| 2 | Sonnet 5.5 | A settled design in prose that must match exactly in two places (Check E). |

---

## Stage 1 — `config-audit.sh` reads an auto-memory folder   [done 2026-12-15]
- [x] Take an optional first argument, an auto-memory folder. When it is a directory, list its
      Markdown files (none under a `.git/` inside it) in the line counts, shown as `~/…` — files:
      `plugin/scripts/config-audit.sh`
- [x] Apply the 5 KB check to its topic notes, and flag its `MEMORY.md` when it is over 200 lines
      or 25 KB, the part that loads at start
- [x] Check its paths as a project file's: a relative path resolves against the project
- [x] A missing, empty or non-directory argument adds nothing; the script still exits 0
- [x] `guards.sh` cases for each behaviour; `mutate.sh` on each new line, with the mutant list in
      Deviations — files: `plugin/scripts/tests/guards.sh`
- Acceptance: `all-awks.sh` passes under awk, mawk and gawk; every new behaviour has a case that
  a mutant fails; the script still writes nothing and exits 0.

## Stage 2 — The retro and the docs   [done 2026-12-15]
- [x] The retro passes the auto-memory folder its context names, if any, reads its files with
      the others, and proposes changes there like anywhere else; with no folder named it says so
      and goes on. `allowed-tools` becomes `Bash(${CLAUDE_PLUGIN_ROOT}/scripts/config-audit.sh *)`
      — files: `plugin/skills/retro/SKILL.md`, Appendix L in
      `docs/appendices/skills-and-commands.md`
- [x] Appendix L's opening paragraph: the audit also reads the folder Claude passes
- [x] §1's memory paragraph: auto memory gets the same discipline; its `MEMORY.md` loads up to
      200 lines or 25 KB each session; the retro audits it — files: `docs/methodology.md`
- [x] `plugin/README.md` and `docs/plugin.md`, where they describe the audit
- [x] Delete the backlog item; add an Unreleased line to `CHANGELOG.md`
- Acceptance: the consistency hook is clean (Check E); `claude plugin validate plugin` and
  `claude plugin validate .` pass; `uv run zensical build --strict` is clean; a live
  `/minnel:retro` run with the edited plugin lists the auto-memory folder and proposes changes
  without making them, recorded with the Claude Code version.
- [x] Live `/minnel:retro` run with `claude --plugin-dir ./plugin`

---

## Deviations
- 2026-12-15, before Stage 1 — the branch starts from `chore/backlog-retro-auto-memory`, not
  main, since that branch isn't merged yet. Rebase onto main once it is.
- 2026-12-15, Stage 1 — an argument that isn't a directory prints one line, "Auto-memory folder
  not found, skipped: <path>", rather than nothing, so the retro can say why the folder is
  missing. A quoted `~/` argument is expanded, and a trailing slash dropped.
- 2026-12-15, Stage 1 — `MEMORY.md`'s 25 KB is taken as 25,000 bytes: the docs don't say 1,000
  or 1,024, and the lower figure flags an index that might be cut.
- 2026-12-15, Stage 1 — `mutate.sh scripts/config-audit.sh` on the tree committed with this
  entry: 16 mutants, 13 caught after two cases were added, 3 left with a reason:
  - caught: the `~/` expansion removed; the trailing-slash strip removed (after its case moved to
    a flagged index); `-d` → `-e`; the `.git` prune removed; the 5 KB check limited to agent
    memory again (`if true`); `-gt 200` → `-ge 200`; `-gt 25000` → `-ge 25000`; the line test
    removed; the byte test removed; the not-found line removed (`elif false`); the index let into
    the 5 KB check; `if [ -f "$idx" ]` → `if true`; listing whatever was passed
    (`$MEM_DIR` → `$MEM_ARG` in the guard and `find` together).
  - not pinned, with reason: dropping `sort` (it only keeps the order stable between runs); the
    guard alone or `find`'s argument alone switched to `$MEM_ARG` (each is covered by the other:
    `find -L ""` lists nothing, and the guard stops `find` when no folder was found).
- 2026-12-15, Stage 2 — checks on this commit: `all-awks.sh` passed 400 cases under awk
  (20200816), mawk 1.3.4 and gawk 5.4.2; `claude plugin validate plugin` and
  `claude plugin validate .` passed; `uv run zensical build --strict` found no issues; the
  consistency hook was clean on each edited doc.
- 2026-12-15, Stage 2 — the live run is left to you: a `claude -p` session started from this one
  may run without auto memory (the memory page says a session started by another Claude Code
  session can't turn it back on), so its context wouldn't name the folder.
- 2026-12-15, Stage 2 — live run: `/minnel:retro` in the CLI with `claude --plugin-dir ./plugin`,
  Claude Code 2.1.347, Sonnet 5.5. The audit read the auto-memory folder: the retro flagged a
  topic note there over 5 KB and proposed splitting it, and it applied nothing. The start-up
  update check still said "0.17.0 installed, 0.18.0 latest" with the edited copy loaded.
- 2026-12-15 — review of a33af55..73e3955: thorough (`effort: high`), after `/code-review high`
  on the same range (5 findings). Reviewer: no Critical; 2 Warnings (three mutants the list left
  out survived: `find -L` → `find`, `*.md` dropped, the `/` guard removed; the 201-line index
  with no final newline counted as 200); 3 Suggestions (bound the folder argument, duplicate
  listing on overlap, a folder named `-…`). Reviewer: 4 min 52 s, 92,625 tokens.
- 2026-12-15 — review fixes: a folder without a `MEMORY.md` is refused with one line ("No
  auto-memory folder with a MEMORY.md, skipped: <path>"), which bounds a wrong argument such as
  `/` or `~/`; cases for a symlinked folder and a non-Markdown file. Mutants: `find -L` → `find`,
  `*.md` dropped and the `MEMORY.md` check dropped are caught. A first case passed the real `/`:
  with the `MEMORY.md` check dropped, `find -L /` walked the whole disk until stopped by hand. That
  case is gone and `.claude/rules/plugin-tests.md` keeps cases inside their throwaway folders; the
  `/` guard survives, with the reason that it only bounds a real system path.
- 2026-12-15 — mutation runs made faster on this branch, as the backlog item proposed, since its
  review re-run covers `guards.sh` anyway. `guards.sh` runs one script's cases when
  `MINNEL_GUARDS_ONLY` names it; `mutate.sh` now starts `mutate.py` (Python 3.11+, standard
  library), which sets that filter for a mutant of `scripts/<name>.sh`, runs mutants one per CPU
  (`MINNEL_MUTATE_JOBS`), stops one past a timeout (`MINNEL_MUTATE_TIMEOUT`, default ten times
  the unchanged run, at least 30 s) and points the suites' temp folders inside its own. Python
  because the parallel runs, timeout and clean-up on interrupt are short and clear there; the
  suites stay bash. Measured on this Mac: the 19 `config-audit.sh` mutants above, same results
  (16 caught; survivors `[ -d ]` → `[ -e ]`, now equivalent behind the `MEMORY.md` check, `sort`
  and the `/` guard), 29 s at 8 jobs and 80 s at 1, against about 6 minutes for 14 before; a
  `command-segments.awk` mutant still runs the whole suite (52 s). A full `guards.sh` run prints
  the same lines as before. Stopping a run by SIGINT or SIGTERM, during the unchanged run or a
  mutant, exits 130 with no suite left running and no folder left behind; the suites' `mktemp -d`
  now names a template under `$TMPDIR`, since macOS's mktemp ignores `TMPDIR` without one.
  Checks on this commit: `all-awks.sh` passes under awk, mawk and gawk (no skip); `claude plugin
  validate plugin` and `claude plugin validate .` pass; `uv run zensical build --strict` reports
  no issues.
- 2026-12-15 — review re-run of 73e3955..c136c01, thorough, after `/code-review high` (6
  findings, run inline). Reviewer: no Critical; 2 Warnings, both `/code-review` findings it
  confirmed (`mutate.sh` gave Python 3.9 a traceback; a timed-out mutant counted as caught, which
  it re-rated from nit); Suggestions on `plugin-tests.md`'s scope, `CONTRIBUTING.md`'s filter
  sentence, Appendix L's `config-audit.sh` paragraph and interrupt windows in `mutate.py`. It added
  one mutant, `[ -f "$MEM_ARG/MEMORY.md" ]` → `[ -e ... ]`, which survives: it differs only when
  `MEMORY.md` is a folder, which nothing claims. 8 min 34 s, 112,520 tokens.
- 2026-12-15 — fixes after that run, checked against their findings (no further run is due):
  `mutate.sh` checks for Python 3.11 before it starts `mutate.py` (a 3.9 `python3` now prints the
  version message and exits 2); a timed-out mutant fails the run, and one that still times out at
  one job is listed as caught (timeout); `plugin-tests.md` covers only scripts that read, walk or
  write files; `CONTRIBUTING.md` limits the filter to `scripts/*.sh`; Appendix L says the folder
  must hold a `MEMORY.md`. Interrupt windows, text-mode reads, the SIGTERM exit code and the
  worktree fixture left as they are. Checks on this commit: `all-awks.sh` passes under awk, mawk and
  gawk (405 cases each, no skip); both validations pass; `uv run zensical build --strict` reports no
  issues; the consistency hook is clean on the edited docs.

## Decisions
- 2026-12-15 — Claude passes the auto-memory folder to the audit; the script doesn't work it out
  — because how `<project>` is derived isn't documented, three settings can move the folder, and
  no environment variable or hook field gives it. Claude's context names the folder while auto
  memory is on: seen in the system prompt on Claude Code 2.1.347, not documented.
- 2026-12-15 — drop the backlog item's second half, consolidating the reviewer's notes beside
  recent review reports — because no review report is stored, only summaries in plans and pull
  requests, and merging or pruning notes is already in the retro's checks.
- 2026-12-15 — no new check beyond the `MEMORY.md` load limit — because the line counts, the
  5 KB check and the dead-path check carry over. Claude Code already asks Claude to rewrite an
  index that overflows when it writes one, so the limit catches an index that grew another way.
- 2026-12-15 — keep the script change rather than only telling the retro to read the folder —
  because the retro starts from the audit's output; without it the size and path checks rest on
  Claude reading every note.

## Corrections
- 2026-12-15 — retro: 0 escaped of 3 fixes since daf5b3f, up to the next plan at 3ebf668;
  b249302 came from its branch's review, though its per-file count repairs 4ddcaf3e
