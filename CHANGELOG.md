# Changelog

All notable, user-facing changes to this methodology. Format: Keep a Changelog;
versions follow SemVer.

## [Unreleased]

### Changed
- The `code-reviewer` agent (Appendix A) no longer reports its own memory notes as findings, unless
  a committed one holds a secret or personal data. It splits or corrects a note itself, and ends its
  report with a line naming the notes it changed. `/minnel:premerge` (Appendix R) passes that line
  on, and says that those notes are still to be committed.
- The methodology says what use Minnel has had: one developer, on this and eleven other projects.
- The methodology says where to start: six pieces, when to add each, and what waits for releases.
- The worked example now traces a feature in another project, with its cost and what was skipped.
- The methodology and the plugin guide say a guard's ask still reaches you in `auto` mode, and that
  a push set to allow goes through there.
- The methodology says what Claude Code already covers (`CLAUDE.md` and a plan-mode plan reloaded
  after a compaction, `# Compact instructions`, `/doctor prompt-audit`) and opens with the four
  things Minnel adds. The README no longer says a compaction drops the plan.
- The methodology is easier to look things up in: a "Where to find it" table near the top, a
  "Review before merge" heading, and compaction, plan mode, worktree and ADR defined on first
  use. "Solo-developer discipline" (§7) is now "Review and commit discipline", and the two
  diagrams that repeated their prose are gone.
- Review and commit discipline (§7) says what to read yourself before a merge, with what the review
  misses, and hooks (§6) name a `Stop` hook as the deterministic half of Accept.
- The methodology says it isn't written for teams yet, what one review costs on a long branch, and
  that the check hook wants a check of the edited file, not a whole build.
- The methodology no longer retells what Claude Code's docs, the appendices and the field notes
  hold (the built-in agents, frontmatter fields, a skills primer), so the additions above leave
  it about as long as it was. The subagent roster's table and frontmatter notes moved beside
  Appendices A and B, and tips on naming a session beside the wrap skill (Appendix N).
- More of the methodology moved to where it is looked up: release, roadmap and changelog detail
  beside Appendices F, H and M; who starts a skill to the plugin guide; the model and mode table to
  the field notes; the list of projects to the plugin guide. "Model / mode decision matrix" (§5) is
  now "Models and permission modes".

### Fixed
- The methodology allows for `auto` as the mode a session starts in, a hook that fails letting the
  call through, and a subagent's worktree branching from the default branch.
- Solo product discipline (§8) no longer gives its own footprint as the whole methodology's.
- The retro (§8) no longer says the process is the product, which holds only in this repository.
- The methodology agrees with itself and the template on when a plan gets a file (work that must
  outlive the session), on what a `tools` list limits, and names the four things solo product
  discipline (§8) keeps.
- Sessions and git hygiene (§9) names the files every branch edits, and says to rebase before the
  first push or push with `--force-with-lease`, which the bash guard lets through to a prompt.
- Context architecture (§1) says how a subagent's memory loads, and the field notes say which copy
  of a project hook runs under `claude --worktree`.
- The methodology, the field notes and Appendix Q match Claude Code's docs on six points: which
  worktree sessions run the main checkout's hooks, what rewind leaves untracked, that a `/ship` or
  `/steward` watch skips git hooks, what `/security-review` checks, where Claude Code keeps its
  credentials, and that the session recap is on by default.

## [0.28.0] - 2026-12-31

### Added
- The plugin guide has a "Remove Minnel" section: how to turn Minnel off in one repository, move
  from a trial to user scope, or take it out, and what stays behind.
- An "I tried Minnel" issue form, linked from the README and the plugin guide, asks how a trial
  went.
- `docs-consistency.sh --changed <base>`, in this repository's consistency hook, checks every file
  a branch changed and names the checks each one got. Run by hand with no input, the hook now says
  that nothing was checked.
- This repository's consistency hook has a bare-number check: it flags a section number outside
  parentheses, such as `§10 says`, in the docs (the backlog and a live plan included),
  `README.md`, `CONTRIBUTING.md`, the templates and the changelog's Unreleased section. ADRs,
  released entries and archived plans are left alone.

### Changed
- The quick start installs Minnel in one repository first, with `--scope local`, and says what a
  user-scope install reaches: every repository on the machine, guards included.
- `docs/plugin.md` is now the plugin guide, for installing, configuring, updating and removing
  Minnel. Its sections follow a user's tasks, and a new "Settings" section tabulates what a
  project can change. How its claims were tested, and the review trials' figures, are in the field
  notes, and the table of what the plugin ships is in the appendix index,
  `docs/appendices/README.md`. Its advice on packaging your own setup is gone: the methodology
  links Anthropic's plugin docs and example plugin instead.
- The methodology treats rituals as skills, since Claude Code has merged custom commands into
  skills. Its skills section (§10) is now titled "Skills and rituals", and says when to move a
  ritual copied into `.claude/commands/`, which keeps working. The appendix file for the example
  skill and the rituals (Appendices I to N, P and R) is `docs/appendices/skills.md`, and the site
  redirects its old address.
- Appendices J to N, P and R show each ritual as `.claude/skills/<name>/SKILL.md`, the file the
  plugin ships, where they showed a `.claude/commands/` file. Appendix L's retro keeps
  `config-audit.sh` in the skill's own folder, and Appendix J says what a project skill named
  `plan` does to Claude Code's built-in `/plan`.
- The docs, the `code-reviewer` agent and the `premerge` skill call Claude Code's `/code-review`
  a bundled skill, as its commands reference does. They said "built-in".
- This repository's consistency hook compares the appendix copy of each ritual (Appendices J to
  N, P and R) with the plugin's whole `SKILL.md`, the `name` and `argument-hint` keys included.

### Fixed
- `/minnel:doctor` checks the install entry that sets the version for the repository: the first
  one listed, at any scope. Its update command clears its own warning.
- `/minnel:doctor` and the plugin guide no longer advise a reinstall when another project-scope
  entry is listed first. The reinstall left the older version loading. If you ran it, run the
  doctor again.

## [0.27.0] - 2026-12-29

### Added
- The test-directory guard (Appendix B) lets `test-writer` write a test that sits outside a test
  directory. It accepts Go, Python, JavaScript and TypeScript files by the names their test runners
  collect, such as `a_test.go`, `test_a.py`, `conftest.py` and `a.test.ts`, and any folder whose
  name ends in `Tests`, such as Swift's `Tests/`. A production file named that way, or kept in
  such a folder, gets through too.

### Fixed
- `/minnel:doctor` gives a command that works when another project-scope entry of the repository,
  such as a worktree's, is listed before the project's own. On Claude Code 2.1.358 a project-scope
  update moves only the first one listed whose folder still exists, so the update it advised never
  cleared the warning. It now names the entry in front and gives the command that reinstalls Minnel
  in the project's folder. The other entry stays first, so the warning can return at the next
  release, with the same fix.
- The plugin doc says which entry a project-scope update moves. It said the update always moves the
  main checkout's.

## [0.26.0] - 2026-12-29

### Changed
- `/wrap` (Appendix N) ends with three fixed lines, `Name`, `Landed` and `Left open`, once every
  write and commit it offered has an answer. `Left open` is new: it lists unfinished work with
  where it is recorded, or "not recorded", a live plan's remaining stages, a pending review and
  merge, and any of the session's changes still uncommitted.
- `/wrap` offers a plan or backlog line for unfinished work that no file or issue records yet.
- `/wrap` names the session after its work, in a plain phrase such as "Importer retry on timeout",
  instead of after the plan. `Landed` gives the plan's path.

## [0.25.0] - 2026-12-27

### Added
- `/minnel:scaffold` asks whether to write an architecture document. Yes writes a skeleton to
  `docs/architecture.md` (components, data model, boundaries, rationale); no leaves the pointers
  to it out of `CLAUDE.md`; a document the project keeps elsewhere gets the pointers. The
  skeleton is `templates/architecture.template.md`, and the consistency hook's drift check
  compares it with the scaffold's copy. The `CLAUDE.md` template's opening comment says to
  delete its two pointers while there is no document.
- `/plan` (Appendix J) reads the architecture document for a structural task, and context
  architecture (§1) says a project with nothing to explain yet carries no pointer to one.
- `/minnel:vacuum` sweeps Claude Code's auto memory across every project on the machine. A new
  read-only script, `memory-folders.sh`, lists each memory folder under `~/.claude/projects/`
  with its project's path and index. The skill finds notes saved in a project they aren't about
  and says where each belongs. It names the folders whose project is gone and the quiet ones,
  with the `claude purge --dry-run` command for each whose path is known. It changes nothing
  until approved, then moves the notes approved for another folder; it overwrites no note and
  deletes no folder. It ships only with the plugin.
- The field notes say what Claude Code 2.1.355 lets a skill read in other projects' memory
  folders, how it names a project's folder, and what `claude purge` and the transcript clean-up
  remove.

### Fixed
- `/minnel:retro`'s audit prints no `printf` error on standard error in a project with a long
  file list, where SIGPIPE is ignored, as on a GitHub Actions runner.
- `/minnel:retro`'s audit measures the auto-memory index correctly under mawk 1.3.4 20240123,
  the `awk` of Ubuntu 24.04. There it counted comments indented two or three spaces that
  Claude Code drops, so it could report an index as past what loads when it wasn't.

## [0.24.0] - 2026-12-23

### Added
- Context architecture (§1) lists Claude Code's auto memory as a layer, and the field notes say
  where its folder lives and how to move it.
- Solo-developer discipline (§7) and the template's "Review before merge" rule say to keep
  auto-merge off while anything that pushes on its own, such as Auto-fix or a `/ship` or
  `/steward` watch, can push to the pull request: a commit pushed after the review would merge
  unread.
- `/premerge` (Appendix R) records each finding under its run's `review:` line in the plan.
  `/retro` (Appendix L) reads them: it proposes a durable fix for a kind of finding that recurs,
  and proposes tidying the reviewer's notes against them.

## [0.23.0] - 2026-12-22

### Added
- `/minnel:wrap` records work a session did itself that a custom subagent covers, as
  `undelegated:` lines in the plan's Corrections. Where it recurs, `/minnel:retro` proposes a
  `CLAUDE.md` line that hands the work to the subagent.
- The field notes say how Claude Code 2.1.354 counts an auto-memory `MEMORY.md` against its limit,
  where it warns, and which saved memories `/doctor prompt-audit` raises.
- The field notes compare `/doctor prompt-audit` with the retro's sweep on a seeded project, and
  give a trial of what gets tests handed to `test-writer`.

### Changed
- `/minnel:premerge` runs a standard review with the reviewer alone again: `/code-review medium`
  no longer runs before it. Replayed on Sonnet 5.6, the pair cost twice as much and found no more
  of the defects that two branches later had fixed. A thorough review still runs
  `/code-review high` first.
- `/minnel:retro`'s prune reads the project's skills, commands and subagents as well as its rules
  and memory.
- The subagent roster (§4) says not to rely on a subagent's `description` to send work its way:
  in a trial only a `CLAUDE.md` line or a prompt hint did.

### Fixed
- `/minnel:retro`'s audit counts an auto-memory `MEMORY.md` by Claude Code 2.1.354's rules: 25,000
  characters, not bytes, after frontmatter, comments that start a line and blank lines at either
  end. The field notes list the rules and where the audit can still differ.

## [0.22.0] - 2026-12-22

### Added
- A paths file, `.claude/minnel.json`, for a project whose layout isn't the default. It names the
  Definition of Done, backlog, plans folder, active-plan pointer and changelog. The plan-recovery
  hook finds the plan with it and tells Claude the paths at each session start, for the rituals to
  use. `/minnel:doctor` checks it, `minnel:code-reviewer` and `minnel:test-writer` read it, and
  `/minnel:scaffold` writes it. `MINNEL_PLAN_RECOVERY=off` leaves the paths line on.

### Changed
- The field notes name the Opus 5.6 and Sonnet 5.6 IDs, which need Claude Code 2.1.354 or later,
  and their default effort, `medium`. A level saved for the 5.5 models doesn't carry over.

### Fixed
- The plan-recovery hook, `/minnel:doctor` and the retro's audit find a project in a subfolder of
  its repository by its paths file, or its Definition of Done or backlog at the default path. A
  project with none of these needs a `.claude/minnel.json` holding `{}`.
- `/minnel:doctor` no longer counts a project-scope install made at the repository's root when the
  session started in a subfolder, where Claude Code doesn't load it.
- The methodology no longer says the built-in Explore agent runs on Haiku: it takes the session's
  model (under Fable, usually Opus). The field notes say how to run it on a cheaper one.
- The field notes no longer say a Haiku-backed agent loads every MCP tool schema: Tool Search
  works on Haiku 4.5 and later.

## [0.21.2] - 2026-12-15

### Changed
- The methodology's commands table (§10) lists `/minnel:premerge` beside the six rituals, in the
  order they run, and solo-developer discipline (§7) points to the premerge skill (Appendix R)
  for the re-run rules.
- Version and trial detail in the methodology's subagent roster (§4) moved to the field notes, and
  its model and effort advice is split into two paragraphs.
- The methodology opens with a map of how its sections fit, and solo product discipline (§8) has
  subheadings that show in the page's contents.

### Fixed
- `/minnel:retro` counts escaped fixes only up to the next plan's start, so each fix counts in one
  plan's retro, and writes its dated `retro:` line into the plan itself, so a retro nobody follows
  up still leaves its count.
- The methodology's core-loop, hooks and rituals charts run top to bottom so they read on a
  phone, and show the pre-merge review on a branch's last stage rather than after every task.

## [0.21.1] - 2026-12-15

### Fixed
- `/minnel:wrap` offers to commit a plan's archive move next, since the move is staged at once and
  a later commit would otherwise sweep it in.

## [0.21.0] - 2026-12-15

### Changed
- `minnel:code-reviewer` starts without `CLAUDE.md` files (`omitClaudeMd`, Claude Code 2.1.271 or
  later), cutting a light review's start by about 44%; it reads the project's Definition of Done
  itself, and your user-level `CLAUDE.md` and unconditional rules no longer reach it at start.
- `/minnel:premerge` runs Claude Code's `/code-review medium` before a standard review, as it runs
  `/code-review high` before a thorough one, and the reviewer judges its findings.

## [0.20.0] - 2026-12-15

### Added
- `/minnel:retro` audits Claude Code's auto-memory folder as well, when the folder holds a
  `MEMORY.md`, and flags a `MEMORY.md` past the 200 lines or 25 KB that load at session start.
  The context architecture (§1) gives auto memory the same discipline as agent memory.

### Changed
- The repository's consistency hook names its checks (the drift check, the line-length check and
  so on) where it lettered them A to H, and a new rule asks docs to name a section, appendix or
  check before giving its number or letter.
- `/minnel:plan` (Appendix J) and the plugin's hook descriptions no longer cite methodology
  section numbers, which a project using the plugin has no copy of.
- The methodology, field notes and plugin guide no longer use a bare `§N` as a noun: such a
  citation names its section first, as in "the core loop (§2)".

### Fixed
- `config-audit.sh` counts a file's last line when it has no final newline.
- The plan-recovery hook counts a stage marked `[done YYYY-MM-DD]` as done, so it names the
  next open stage as the current one instead of the finished stage. The plan skeleton
  (Appendix D) shows the dated marker.

## [0.19.0] - 2026-12-15

### Added
- `/minnel:premerge` (Appendix R) starts the pre-merge review at a depth sized to the change. A
  thorough review runs the built-in `/code-review high` first; a light one runs on Sonnet, unless
  the working agreement names the reviewer's model. The consistency hook compares the skill with
  Appendix R.

### Changed
- `/minnel:scaffold` and Appendix Q keep a global hooks dispatcher running: the tracked
  `commit-msg` hook is reached through a stub in `.git/hooks` instead of a local `core.hooksPath`.
- `minnel:code-reviewer`'s description and the plugin docs set it apart from Claude Code's built-in
  `/code-review`: a `/code-review` run is not the pre-merge review.
- The reviewer's re-run rules move from its description into `/minnel:premerge`, and the working
  agreement in the template now starts the review with it.

### Removed
- The bash guard no longer blocks a recursive, forced `rm`, since `rm -r` deleted as much and
  got through. It still blocks a force push, `DROP TABLE` and skipping git hooks.

### Fixed
- The audience line no longer names small teams, which the docs don't cover: §7 and §8 are
  written for one person.

## [0.18.0] - 2026-12-14

### Added
- `/minnel:release` checks that CI passed on the release's commit on the main branch before it
  tags the release.

### Changed
- `/minnel:release` checks each changelog entry it shortens against the doc the entry describes.

## [0.17.0] - 2026-12-12

### Added
- `/minnel:retro` counts escaped defects (`fix` commits that repair work already on the main
  branch before their branch began) and records the count as a dated `retro:` line.

### Changed
- The code reviewer sizes each review to the change: `effort: low` by default, `medium` for
  ordinary code, `high` for hooks, scripts and other risky changes. It says when a run was too
  shallow, and Claude reports each review's time.
- Reviewer memory notes are capped at about 5 KB; `config-audit.sh` lists larger ones for
  `/minnel:retro` to split or trim.
- The doc site builds with uv (`uv sync`), replacing `requirements.txt`.

## [0.16.0] - 2026-12-09

### Changed
- The check hook reports a failing check as context rather than blocking, so a change can stay
  red until its last step.
- The check command gets the edited file's path in `MINNEL_EDITED_FILE`.
- `/minnel:scaffold` prefers a check of the edited file to one of the whole project, and times it.
- `/minnel:scaffold` asks which model the reviewer runs on, as an alias such as `sonnet`, and
  adds it to the template's review rule unless you keep the main session's.

### Fixed
- §4 no longer says `CLAUDE_CODE_SUBAGENT_MODEL` can change the reviewer's model.
- `/minnel:retro`'s config audit no longer lists a test node id (`tests/x.py::test_y`) as missing.

## [0.15.1] - 2026-12-02

### Added
- `docs/field-notes.md`: dated notes on the Claude Code behaviour that changes with its version.

### Changed
- The methodology is a fifth shorter, with the same sections and advice: each repeated fact has
  one home, and version-dependent detail moved to the field notes.
- The worked example traces 0.15.0's `/minnel:doctor` fix, a task you can follow without knowing
  this repository's internals.
- `/minnel:doctor`'s description says to run it when asked which version of Minnel runs.
- The plugin doc says a bare `claude plugin update` picks the most specific scope installed for
  the project, so a user-scope install beside a project- or local-scope one needs `--scope user`.
  The plugin README says to pass `--scope` when installs exist at more than one scope.
- The repository's consistency hook flags a line over 100 columns in `docs/worked-example.md`.
- `/release` (Appendix M) keeps a shortened entry's category, and first reads the commits' bodies
  and the plan's review findings for a choice they record about an entry.

## [0.15.0] - 2026-12-02

### Changed
- A Critical fix always gets a reviewer (Appendix A) re-run; otherwise it re-runs at most once on
  a branch, and you check new work after that re-run against the Definition of Done. It cites your
  recorded run of a Definition of Done command while the files the command checks are unchanged,
  and the scaffold's Definition of Done (Appendix E) and §7 ask you to record each run with its
  commit.

### Fixed
- `/wrap` (Appendix N) adds a Corrections section to a plan that lacks one.
- The reviewer (Appendix A) removes scratch folders in a way the bash guard allows.
- `/release` (Appendix M) no longer drops a change when it shortens an entry, and titles the
  GitHub Release.
- The plugin doc says which copy loads when two share a name. The desktop app prefers a copy
  synced from your claude.ai account, so `claude plugin update` doesn't change what it runs; the
  CLI prefers a local install.
- `/minnel:doctor` reports the version of the copy that runs and warns when no install has it.

## [0.14.0] - 2026-12-02

### Added
- An optional check hook (Appendix C). Set `MINNEL_CHECK_COMMAND` to a quick test, lint or type
  check, and after each edit it runs that command in the edited file's checkout and shows Claude
  a failure. It says when the check passes again, a point to commit at (§7). `/minnel:scaffold`
  asks for the command.
- The plugin says at startup when a newer release is out and points to `/minnel:doctor`. It
  looks in the background at most once a day; `MINNEL_UPDATE_CHECK=off` turns it off.
- The plugin doc says which install a git worktree session loads when Minnel is installed at
  project scope, and which update moves it.

### Fixed
- `/minnel:doctor` in a worktree checks the main checkout's project-scope entry, which decides
  what loads. It reports the worktree's own entry, and one whose folder is gone, as deciding
  nothing.

## [0.13.0] - 2026-12-02

### Added
- `/minnel:doctor` checks how the plugin is installed for a project, from its version at each
  scope to stale install entries and missing project files, and says how to fix each finding.
- A diagram beside §10's ritual table shows when each ritual runs.

### Changed
- Claude runs `/accept` (Appendix K) before it reports a stage or non-trivial change done. The
  other rituals stay yours to start (§10).
- `/wrap` (Appendix N) records the session's corrections in the plan, and `/retro` (Appendix L)
  reads them and proposes the fixes.
- The reviewer (Appendix A) keeps each memory note under about 60 lines, and states its re-run
  rule once, in its description, skipping trivial commits and verbatim prose fixes. This
  repository's own notes were split to match.

### Fixed
- `/minnel:triage` (Appendix P) recounts the figures an item's *why now* states.
- The test-directory guard no longer follows a `tests/` symlink out of the repository, and
  Appendix B says how to wire it without the plugin.
- The plugin doc no longer lists `/triage` or the bash and git guards as starting points.

## [0.12.0] - 2026-12-02

### Added
- A plan-recovery hook in the plugin (§3). It names the active plan and its current stage when a
  session starts or resumes and after a compaction, and stays silent when no plan is active.
  Appendix C shows how to wire it without the plugin.
- Check H in the repository's consistency hook flags a tracked file, `CLAUDE.md` and the Markdown
  under `.claude/` included, that names a gitignored path under `docs/`.

### Changed
- `test-writer` (Appendix B) runs the project's own test command, follows its existing tests,
  keeps tests offline and deterministic, and reports a failing assertion instead of weakening it.

### Fixed
- In a worktree session, the plugin's test-directory guard no longer blocks `test-writer` in a
  worktree outside the main checkout, and the retro's audit script reads the worktree it runs in.
  §6 says what `$CLAUDE_PROJECT_DIR` names there.
- §3 and §6 no longer say a `PreCompact` hook can re-inject plan context: its output only steers
  the compaction summary.

## [0.11.0] - 2026-12-02

### Added
- A project can keep its working agreement in `.claude/rules/working-agreement.md` instead of
  `CLAUDE.md` (§1). The reviewer, the Definition of Done and `/minnel:scaffold` follow it there.

### Fixed
- The template and the Definition of Done skeleton (Appendix E) name `minnel:code-reviewer`, so
  a user or project agent called `code-reviewer` no longer runs in place of the plugin's.
- §11 no longer says the working agreement puts pushes, releases and external sends behind your
  approval.
- The repository's consistency hook checks edits made in a worktree.

## [0.10.0] - 2026-12-02

### Added
- §1 and the template say to commit the reviewer's memory notes on the branch, so removing a
  worktree doesn't lose them.

### Changed
- The `code-reviewer` (Appendix A) sizes its review to the change, quotes the invariant it flags,
  checks that tests are offline and deterministic, and gives each finding's file:line.

## [0.9.1] - 2026-11-29

### Changed
- The README and the site's home page say what hooks and subagents are, and the README's Status
  invites issues and feedback.

### Fixed
- §6 lists the directories `test-writer`'s guard allows (it said `Tests/`, which the guard
  blocks) and says the guard doesn't cover a file written through `Bash`.

## [0.9.0] - 2026-11-25

### Added
- The bash guard (Appendix C) blocks Claude from skipping git hooks with `--no-verify` or
  `git commit -n`.
- Check G in the repository's consistency hook flags a line over 100 columns in the hard-wrapped
  files.

## [0.8.0] - 2026-11-25

### Added
- `CONTRIBUTING.md`: how this repository uses Minnel, its checks and the local site build.
- `MINNEL_GIT_GUARD_STAGING` and `MINNEL_BASH_GUARD` set the staging and bash guards to allow, ask
  or block per project.
- Appendix Q, a git `commit-msg` hook that checks the commit style and, for `feat` and `fix`, a
  changelog line. The plugin ships it with the scaffold.

### Changed
- `/minnel:scaffold` proposes the project's conventions from what the repository shows, then
  fills in the files, guard settings and `commit-msg` hook you confirm.
- The README and the site's front page are rewritten for a first-time reader; the repository's own
  setup moves to `CONTRIBUTING.md`. The site is titled "Minnel".
- Check D flags any full date that isn't ISO `YYYY-MM-DD`, and checks `CONTRIBUTING.md` too.

### Fixed
- `/release` (Appendix M) puts the new version heading below an empty `## [Unreleased]`.

## [0.7.1] - 2026-11-25

### Added
- Check F in the repository's consistency hook flags an edited doc with an old "Last updated"
  date.

### Changed
- The repository moved to `minnelhq/minnel`, and the site to <https://minnelhq.github.io/minnel/>.
  GitHub redirects the old repository, not the old site.

### Fixed
- `/release` joins each changelog entry onto one line in GitHub release notes.

## [0.7.0] - 2026-11-25

### Added
- `/release` (Appendix M) and §8 close a merged release with an annotated tag and, where the host
  has them, a published release.
- `/release` proposes what to do with each backlog item still under the version being cut.
- `/triage` (Appendix P) groups Next by release and ends with a roadmap.
- `docs/plugin.md` says how to have Claude run one of Minnel's user-only skills.

### Changed
- The plugin companion is now "Minnel as a plugin", at `docs/plugin.md`; the old address
  redirects.
- The backlog (Appendix F) groups Next under a heading for each release, replacing the inline
  `target:` tag.

### Fixed
- The packaging table in `docs/plugin.md` lists the `CLAUDE.md` template.
- The worked example gives the archived plan's path and says `/wrap` archives the plan.
- §8's backlog diagram runs top to bottom, so it reads at phone width.

## [0.6.0] - 2026-11-24

### Added
- `/retro` (Appendix L) proposes prunings as well as additions, starting from a new read-only
  script, `config-audit.sh`.
- The `code-reviewer` (Appendix A) keeps its memory short and updates a note a finding
  contradicts.
- `/wrap` (Appendix N) closes and archives a finished plan, replacing this repository's
  `close-plan` skill.

### Changed
- The site's home page links the template and the changelog, and names the README's audience.

### Fixed
- The guards and their Appendix C copies read the tool call with `printf`, so `POSIXLY_CORRECT`
  on macOS no longer lets calls through unchecked.
- The `CLAUDE.md` template names the plugin's `minnel:code-reviewer` and `/minnel:` skills.
- §9 says `.worktreeinclude` doesn't copy a folder that is a git repository of its own.
- §9 calls `/security-review` a built-in command, not a plugin.
- §5's example model IDs name the current models.
- The operating principle and §6 present hooks as checks before CI, not a substitute for it. §6's
  heading and anchor changed.
- §7 gives the reason to run the review subagent with or without a PR reviewer.
- §3 asks for one active-plan pointer, in a place `CLAUDE.md` names; the template and Appendices
  D and F follow.

## [0.5.0] - 2026-11-24

### Added
- §9 says what a `.worktreeinclude` copies, and when.
- A backlog item can name its target release (Appendix F), which `/minnel:release` checks. §8
  credits the Now–Next–Later shape to Janna Bastow at ProdPad.
- Appendix P, a `/triage` ritual, shipped as `/minnel:triage`.
- Mermaid diagrams for §2, §6 and §8, with mermaid.js served from the site's own assets.

### Changed
- The README's Status says Minnel is maintained.
- The doc site publishes on every push to `main` (ADR 0005).

### Fixed
- `NOTICE` names the product Minnel.
- The install docs say how to update the plugin with `claude plugin update minnel@minnel`.
- The docs no longer call the `code-reviewer` read-only, and its prompt tells it to report, not
  fix.

## [0.4.0] - 2026-11-23

### Added
- Minnel, a Claude Code plugin in `plugin/` with a marketplace at the repository root (ADR 0004).
  It ships the two subagents, the Appendix C guards, the five rituals and `/minnel:scaffold`.
- `MINNEL_GIT_GUARD_COMMITS` and `MINNEL_GIT_GUARD_PUSHES` set the git guard per project.
- Install steps for the plugin in the packaging doc.
- Check E flags drift between an appendix artefact and its plugin copy.
- §9: recovering a checkout that several sessions share.
- §11: a message from another Claude session is untrusted input.
- Appendix D: keeping the plan true when each stage merges on its own branch.

### Changed
- The methodology takes the plugin's name: *Minnel: a file-first operating model for Claude Code*.
- The git guard allows commits, asks before each push and blocks `git commit -a`.
- The `code-reviewer` runs once on the final branch diff, and again only for fixes.
- The `code-reviewer` checks the Definition of Done, personal data and a new dependency's licence.
- `/release` and `/wrap` follow the project's commit style and changelog format.
- §1 names user-level `~/.claude/rules/` for personal conventions.
- The packaging doc describes the plugin this repository ships.
- Plainer prose across the docs.

### Fixed
- §1: when a nested `CLAUDE.md`, and a `.claude/rules/` file without `paths`, load.
- §9: the desktop app gives a session a worktree only when its Worktree option is on.
- §10: set `disable-model-invocation: true` on rituals, as the Appendix J–N commands now do.
- §10: `/accept` doesn't run the reviewer.
- `/release` (Appendix M) reads the version from `$ARGUMENTS`.
- Version headings use Keep a Changelog's hyphen.
- The README names the `close-plan` skill and presents the template's conventions as defaults.
- The Appendix C guards match only where a command starts, and catch more variants.
- Hook commands quote `$CLAUDE_PROJECT_DIR`.

## [0.3.1] - 2026-11-22

### Fixed
- §1: nested `CLAUDE.md` files append, the closest last, and none overrides another.
- The git guard blocks only blanket `git add`, not any path containing a dot.

## [0.3.0] - 2026-11-22

### Added
- Check D flags a `DD/MM/YYYY` date.
- The template has a line for a gitignored private-notes location.
- §1 says memory scopes have no automatic precedence.

### Changed
- The consistency hook and the `add-section` skill skip any gitignored file.
- §11 and Appendix O name the private-notes location by its role.
- The §1 table and the template name tone as a personal convention.
- The README and the site's home page explain the harness and link Claude Code's docs.
- §1 cites Claude Code's cost guidance for skills and hooks.
- The README's Status is in the first person, and the other docs address any reader.
- Dates are ISO `YYYY-MM-DD`.
- The doc site builds with Zensical instead of MkDocs Material (ADR 0003).

### Fixed
- The README gives the doc site's address.
- Corrected "Last updated" dates.
- §11: Anthropic scans each plugin version and reviews new listings.

## [0.2.0] - 2026-06-20

### Added
- A documentation site (MkDocs Material) that renders `docs/` as a searchable site, built in CI.
  It stays an optional build, never needed to read the docs (ADR 0002).

### Changed
- House voice in the README and the main docs.
- Plan first when the approach isn't obvious (§2, §5, Appendix J), not by file count.
- `/plan` (Appendix J) decides whether to plan before drafting.

## [0.1.0] - 2026-06-20

The first version of *A File-First Operating Model for Claude Code*.

### Added
- `docs/methodology.md`, the operating model, §1–§11.
- Appendices A–O: two subagents, project hooks, document skeletons, an example skill and five
  ritual commands.
- `docs/packaging-as-a-plugin.md`, `docs/worked-example.md` and `templates/CLAUDE.template.md`.
- §1 covers the context cost of MCP tool definitions, with Tool Search as the mitigation.
- Plan archiving (§3, Appendix D).
- This repository runs the methodology itself, in `.claude/`.
- Apache-2.0 licence.
