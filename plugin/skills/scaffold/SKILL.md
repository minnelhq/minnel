---
name: scaffold
description: Set up the project files the methodology relies on, which a plugin cannot ship itself — CLAUDE.md, the Definition of Done rule, docs/plans/, docs/backlog.md, docs/design/ and CHANGELOG.md — filled in with the project's conventions, and optionally an architecture document, the guard settings, a check command and a commit-msg hook.
argument-hint: "[files to overwrite]"
disable-model-invocation: true
---

Set up this project for the methodology, filled in with its conventions. The templates are in
`${CLAUDE_SKILL_DIR}/templates/`.

| Template | Project path |
|---|---|
| `CLAUDE.md` | `CLAUDE.md` |
| `definition-of-done.md` | `.claude/rules/definition-of-done.md` |
| `plans-README.md` | `docs/plans/README.md` |
| `backlog.md` | `docs/backlog.md` |
| `design-README.md` | `docs/design/README.md` |
| `architecture.md` | `docs/architecture.md`, only if I ask for it in step 3 |
| `CHANGELOG.md` | `CHANGELOG.md` |
| `commit-msg` | where step 6 says, only if I ask for the hook in step 3 |

Question 6 can move the changelog, and question 13 the Definition of Done, plans folder and backlog.

1. Check which project paths already exist, and read `.claude/minnel.json` if there is one: a path
   it names replaces the table's. An existing file is skipped unless I name it here:
   $ARGUMENTS
2. Read what the project already shows, to propose answers rather than ask from nothing:
   - build, test, lint and run commands from its manifests and scripts (`package.json`,
     `pyproject.toml`, `Makefile`, `Cargo.toml`, `go.mod` and the like);
   - the commit style from `git log --oneline -20`;
   - the changelog's format, path and unreleased heading from an existing changelog;
   - a Definition of Done, backlog or plans folder kept somewhere other than the table's path;
   - an architecture document kept somewhere other than `docs/architecture.md`, such as
     `ARCHITECTURE.md` at the root;
   - a notes folder named in `.gitignore`, confirmed with `git check-ignore`;
   - whether this repository sets `core.hooksPath` (`git config --local core.hooksPath`), and
     whether a global one is set; whether a `commit-msg` hook is already active
     (`git rev-parse --git-path hooks/commit-msg` gives its path), and with a global one, whether
     `$(git rev-parse --git-common-dir)/hooks/commit-msg` exists too; and whether
     `.claude/settings.json` exists;
   - whether `.claude/rules/working-agreement.md` exists, which means the project keeps its
     working agreement there.
3. Ask me once, in one message: a numbered list, each question with its proposed answer, so I
   can accept them all or change some. Propose what step 2 found, else the default given here.
   1. The project's name, and one or two sentences on what it is and for whom.
   2. The build, test, lint and run commands.
   3. Language, spelling and tone for prose and user-facing strings. No default: propose what
      the existing docs use.
   4. The date format (default: ISO `YYYY-MM-DD`).
   5. The commit style (default: Conventional Commits, imperative mood, one concern per commit).
   6. The changelog format (default: Keep a Changelog with SemVer, `CHANGELOG.md` at the root).
   7. A private-notes path, gitignored, that Claude reads but never commits; or none.
   8. Where the active-plan pointer lives (default: the backlog's Now section).
   9. The review gate: no second reviewer, or a human review after the subagent's; which
      branches count as trivial and skip review, if any; and the model the reviewer runs on,
      as an alias such as `sonnet` or `opus`, not a full model ID (default: Sonnet for a
      light review, which `/minnel:premerge` passes, else the main session's, which it
      inherits). Skip this question when the working
      agreement is in `.claude/rules/working-agreement.md`.
   10. Each guard: allow, ask or block. Defaults: blanket staging block, commits allow,
       pushes ask, and block for the bash guard (force push,
       `DROP TABLE`, `--no-verify`).
   11. The check command the plugin's check hook runs after each edit, or none. It runs before
       Claude's next step, so it must take seconds. The command gets the edited file's path in
       `MINNEL_EDITED_FILE`, empty when the edit names no file. Prefer a lint or type check of
       that file alone, guarded on its type and quoted, such as
       `case "$MINNEL_EDITED_FILE" in *.py) ruff check "$MINNEL_EDITED_FILE" ;; esac`. Propose a
       command over the whole project only when no tool from question 2 takes a single file: a
       suite that takes seconds now slows as the project grows. A test runner given a source file finds no
       tests and fails (`pytest` exits 5), so propose one only with a step that maps the edited
       file to its tests. Run the command you propose once, with `MINNEL_EDITED_FILE` set to a
       file it checks, and give the time it took. Propose none when nothing takes seconds.
   12. Whether to install the `commit-msg` hook (Appendix Q), and if so whether it checks that
       a `feat` or `fix` commit adds a changelog line (default: no hook; with the hook, the
       check is on when the commit style has `feat` and `fix` types and the changelog has an
       unreleased heading).
   13. Where the Definition of Done, backlog and plans folder live, if not at the table's paths
       (default: what step 2 found, else the table's paths). Say that a Definition of Done outside
       `.claude/rules/` no longer loads each session, only when a ritual or an agent reads it.
   14. Whether to write an architecture document at `docs/architecture.md`, which `CLAUDE.md`
       points to for the detail that isn't an invariant: components, data model, boundaries,
       rationale (default: yes when the project has source to describe, no for an empty one).
       If step 2 found one elsewhere, propose pointing `CLAUDE.md` at that file and writing
       nothing. Skip this question when `docs/architecture.md` exists and I didn't name it in
       step 1: the pointers then name that file, even if step 2 found another elsewhere.
4. Write each missing file from its template, filling the placeholders my answers cover:
   - `CLAUDE.md`: the name and description, the Commands block, the Conventions lines
     (language, spelling, tone and date format on the first; commit style; changelog; the
     private-notes path, or delete that line), the Active plan line to keep, the review
     sentence to keep, the reviewer's model (or delete that placeholder for the default), and
     the trivial branches (or delete that placeholder). When the working agreement is in
     `.claude/rules/working-agreement.md`, leave out the template's `## Working agreement`
     section, review sentence, reviewer's model and trivial branches included, so the project
     keeps one copy.
   - The Definition of Done: the build, test and lint commands. Delete an item whose command I
     said the project has none of.
   - `docs/backlog.md`: replace the example items with `- (none — no active plan)` under Now
     and `- (none)` under Unscheduled, Later and Parked, and drop the example `### <version>`
     heading.
   - `CHANGELOG.md`: write it only for Keep a Changelog. For another format, skip it and say so.
   - `docs/plans/README.md` and `docs/design/README.md`: copy them, changing only a path that
     moved.
   - `docs/architecture.md`: copy it if I asked for it in question 14. The `CLAUDE.md` you
     write points to the document twice: the paragraph after the invariants that starts
     "Architecture" and the Architecture line under "Where to find more". If the project keeps
     the document elsewhere and I agreed to point at it, write nothing and give that path in
     both, and in the opening comment's line. If I declined, whether to write one or to point
     at the one elsewhere, leave both out, and in the opening comment replace "(linked below)"
     with "(add both pointers when it exists)". In every case, leave out the opening comment's
     sentence about deleting them. A `CLAUDE.md` that already exists stays as it is: if the
     project now has an architecture document that it doesn't name, give me the two pointer
     lines to add; if I declined, name any pointer in it for me to remove.
   - `.claude/minnel.json`: only when a path differs from the default. It is one JSON object that
     holds just the paths that differ, relative to the project root: `definitionOfDone`, `backlog`,
     `plans` (the folder), `changelog`, and `planPointer` when the pointer lives in neither the
     backlog's Now section nor, without a backlog, `CLAUDE.md`. Give no path with `..`, with a
     space at either end or with a character other than letters, digits, spaces and `. _ / -`: the
     plugin ignores it. If the file exists, show me the edit and apply it once I approve. Write each
     template to its path there, and change the default paths inside it to match.
   Leave every placeholder my answers don't cover, such as the invariants and those in the
   architecture document. Do not merge into a file that exists, other than `.claude/minnel.json`
   as above. Writing under `.claude/` asks for my approval; that is expected, so ask rather than
   work around it.
5. Guards and the check: for each guard I set away from its default, add its setting under `env`
   in `.claude/settings.json`: `MINNEL_GIT_GUARD_STAGING`, `MINNEL_GIT_GUARD_COMMITS`,
   `MINNEL_GIT_GUARD_PUSHES` or `MINNEL_BASH_GUARD`, set to `"allow"`, `"ask"` or `"block"`. If I
   named a check command, add `MINNEL_CHECK_COMMAND` set to it. If the file doesn't exist, create
   it with only that `env` block. If it exists, show me the edit and apply it once I approve;
   keep its other keys as they are. Write nothing for defaults or for no check command.
6. Hook, only if I asked for it. Choose where it goes:
   - If this repository sets no `core.hooksPath` of its own, use `.githooks/`.
   - If it sets one to a directory inside the repository that holds tracked files, and
     `git check-ignore <dir>/commit-msg` reports nothing, use that directory.
   - Otherwise stop and ask me: the directory may be one a hook manager generates. For Husky,
     the hook goes in `.husky/commit-msg`.
   - Never use a global hooks directory: the hook would run in every repository.
   - If a `commit-msg` already exists where it would go, skip it unless I named it, and say so.

   Copy `commit-msg` there and make it executable. Then set the settings at its top:
   - `CHANGELOG` to the changelog's path and `UNRELEASED` to its unreleased heading as written,
     from my answer to question 6 or the existing file.
   - `REQUIRE_CHANGELOG=no` if I turned the check off, or if the project has no changelog with
     an unreleased heading. Say which.
   - For a commit style other than Conventional Commits, `SUBJECT` to a pattern for that style,
     and `REQUIRE_CHANGELOG=no` unless the style has `feat` and `fix` types. Show me both.

   Don't run `git config` or write under the git directory yourself. If the repository sets no
   `core.hooksPath`, tell me how to make git run `.githooks/commit-msg`:
   - With no global hooks path, give me `git config core.hooksPath .githooks` to run, and say
     that for this repository it replaces `.git/hooks`, so hooks there need moving into
     `.githooks/`.
   - With a global one, read its `commit-msg`. If it goes on to run the repository's own hook
     from the git directory's `hooks/`, as a dispatcher does, don't propose a local
     `core.hooksPath`: it would stop the global hooks running here. Give me instead a command
     that writes `$(git rev-parse --git-common-dir)/hooks/commit-msg` as an `sh` stub and makes
     it executable. The stub finds `.githooks/commit-msg` under `git rev-parse --show-toplevel`,
     exits 0 if it isn't there (a worktree on a branch from before the hook), and otherwise
     `exec`s it, passing its arguments on, so a copy without its execute bit fails the commit.
     The hook stays tracked, and each worktree runs its own copy. The command checks for that
     file first: if it exists already, it writes nothing and says so, and you ask me to merge
     the two.
   - If the global `commit-msg` doesn't run the repository's hook, or there isn't one, say that
     a local `core.hooksPath` stops the global hooks running in this repository, and ask me
     whether to set it.
7. Report, file by file, what you wrote, what you skipped, and the placeholders I still need to
   fill, the invariants first, then the architecture document's if you wrote it. Give any
   architecture pointer lines an existing `CLAUDE.md` needs added or removed. If you left the
   Working agreement section out of `CLAUDE.md`, say so and name
   `.claude/rules/working-agreement.md` as the reason.

Do not stage or commit anything.
