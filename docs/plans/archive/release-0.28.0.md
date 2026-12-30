# Plan: 0.28.0, a newcomer's first run   (approved 2026-12-30)

**Status:** done (2026-12-30) — a first try of Minnel installs in one repository, has documented
ways out and an issue form to report back on, and the doctor names the install entry that sets the
version. Stage 5, the shorter scaffold, was cut and is back in the backlog. Merged in #135, not
released yet.

## Context

Minnel has had no outside adopters or feedback. 0.28.0 fixes what a newcomer meets first: an
install that reaches every repository on their machine without saying so, no way out documented, a
14-question scaffold, and nowhere obvious to report back. It starts with a repair to our own
checking, because the rest edits the README and published docs, where unchecked errors reached
`main` on 2026-12-29.

## Goal

Someone can try Minnel in one repository, know what it touches, remove it with documented
commands, set it up by answering a few questions, and say how it went. A minor release: two
`feat`, two `fix` (the first try, and the doctor's local-scope advice it now depends on) and one
`chore`.

## Out of scope

- Running `--changed` on pull requests in CI. A spelling-only edit may keep its "Last updated"
  date, so the check has false positives a person must judge.
- Telling adopters about project files that fall behind (0.29.0).
- New behaviour in the guards, or new defaults for them.
- An uninstall command or skill. Documented commands come first.
- Cutting the release.

## Branches

Stages 1 to 4 are one branch and pull request. The docs and the form take effect at that merge,
without a release. Stage 5 is a second branch, since it waits on watching a newcomer set Minnel
up, which should happen on the merged docs. If that hasn't happened when the maintainer wants to
cut 0.28.0, Stage 5 goes back to the backlog and the plan closes without it.

---

## Stage 1 — `docs-consistency.sh --changed <base>`   [done]

Suggested model: Sonnet 5.6. The behaviour is settled below and easy to check. Move up to Opus 5.6
if the hook's existing output changes and the cause isn't plain.

Behaviour:
- Reads every file that differs from the merge base of `<base>` and `HEAD`: committed, uncommitted
  and untracked, not ignored. Takes its root from the current directory's checkout. Handles
  spaces.
- Prints a line for each file: the checks it got with `ok` or its findings, or that no check
  covers it. Ends with a count of files read, with findings, covered by no check, and deleted.
- Exits 0 when clean, 1 with findings, and 2 when it couldn't run (no base, unknown base, no git).
- "Last updated" is compared with today for a file with uncommitted edits, else with the date of
  the file's last commit. Otherwise a doc edited yesterday would fail today.
- Run by hand with empty input and no `--changed`, it says nothing was checked and exits 1, where
  it now exits 0 in silence.

Steps:
- [x] Cases first, through `minnel:test-writer`, in a new
      `.claude/hooks/tests/docs-consistency.sh` with throwaway repositories: each behaviour above,
      plus a bad line in a committed, an uncommitted and an untracked file, a file no check
      covers, and a worktree. The hook has no tests today, so add one case for each of its eight
      checks through the normal JSON input
- [x] The mode. Replace the four copies of the "print findings and exit" block with one function
      that also records which checks ran, so the report can't disagree with the gates — files:
      `.claude/hooks/docs-consistency.sh`
- [x] Run the new suite in CI beside `guards.sh` — files: `.github/workflows/guards.yml`
- [x] Name the command in the Definition of Done's internal consistency item, in place of
      `add-section`'s one-file recipe (step 4), and in `CONTRIBUTING.md`; changelog — files:
      `.claude/rules/definition-of-done.md`, `.claude/skills/add-section/SKILL.md`,
      `CONTRIBUTING.md`, `CHANGELOG.md`
- Acceptance:
  - For every tracked file, the hook's output and exit code through JSON input match `main`'s,
    clean and with a seeded fault.
  - In a scratch clone at `0da10bc`, the 0.27.0 merge, with base `b696cd2`, it reports the two
    faults that reached `main`: line 166 of the plan at 101 columns, and `docs/plugin.md` dated
    2026-12-23 but last committed 2026-12-29.
  - A branch of 20 files takes under 10 s. One file takes about 0.2 s now.

## Stage 2 — the first try is easy to limit and undo   [done]

Suggested model: Opus 5.6. It turns on probes and a choice of scope.

- [x] Probe on the installed Claude Code, in a separate `CLAUDE_CONFIG_DIR` and a scratch
      repository, with a scratch plugin whose startup hook prints a marker. For local and project
      scope: which files change, and whether the plugin loads in the main checkout, a subfolder, a
      `claude --worktree` session and a session after `EnterWorktree`. After `uninstall` and after
      `marketplace remove`: what is left in settings, `installed_plugins.json`, the cache and the
      data folder. At user scope: whether hooks run in a folder not yet trusted. Record it here
- [x] Choose the scope: **local**, if it loads in a worktree. Claude Code's docs recommend local
      for trying a plugin in one repository, and it leaves tracked files alone, but don't say
      whether a worktree loads it. If it doesn't, recommend local with that limit stated, since a
      first try seldom starts in a worktree
- [x] Rewrite the quick start in its three copies: the trial command first, then user scope with
      what it reaches (guards on every `Bash` call in every repository, a prompt before each `git
      push`) — files: `README.md`, `docs/index.md`, `plugin/README.md`
- [x] Add "Remove Minnel" to the plugin doc, linked from the quick starts: turn it off without
      removing it, uninstall at each scope, remove the marketplace, and what stays (project files,
      `MINNEL_*` settings under `env`, a `commit-msg` hook and its `core.hooksPath`), with how to
      remove each. Say how to go from a trial to user scope — files: `docs/plugin.md`
- [x] The doctor's local-scope advice, now that local is recommended: it checks the entry that
      sets the repository's version (see Deviations for why not a reinstall). Cases first, through
      `minnel:test-writer`, including a subfolder. Take that item out of Unscheduled — files:
      `plugin/scripts/doctor.sh`, `plugin/scripts/tests/guards.sh`, `docs/plugin.md`
- [x] Changelog — files: `CHANGELOG.md`
- Acceptance:
  - In a scratch repository, the trial command, the scaffold and then the removal steps, each run
    word for word, leave exactly what the doc says stays, and `git status` shows nothing else.
  - With a worktree's local entry first, the doctor's command clears its own warning.
  - The three quick starts give the same commands.
  - Met, but for the scaffold's own run, which Stage 4 has (see Deviations).

## Stage 3 — a feedback route   [done]

Suggested model: Sonnet 5.6. Small and easy to check.

- [x] An issue form, "I tried Minnel": what kind of project, where you got stuck, what you turned
      off, whether you kept it, and optional `/minnel:doctor` output. The doctor field says the
      output holds local paths, your user name among them, and to edit them out. Only the first
      two are required. It uses no label, and blank issues stay on — files:
      `.github/ISSUE_TEMPLATE/tried-minnel.yml`
- [x] Link the form from the README's Status and the plugin doc's removal section, where someone
      giving up will be — files: `README.md`, `docs/plugin.md`
- [x] Changelog
- Acceptance: the YAML parses, and every key is one GitHub's issue-form docs list. After the
  merge, the form opens from the README's link in a signed-in browser. No test issue is submitted.

## Stage 4 — live run, review, merge   [done]

Suggested model: Opus 5.6 for the live run. The reviewer follows the project's rules.

- [x] Live run of the hook, the doctor and the scaffold in a signed-in CLI session, recorded with
      the Claude Code version. The scaffold's run finishes Stage 2's first acceptance line: after
      it, the removal steps leave what the doc lists
- [x] Mutants for each new behaviour of the doctor and the hook, and `mutate.sh --added` on
      `doctor.sh`. That runner covers only `plugin/`, so the hook's mutants are made by hand
- [x] `all-awks.sh`, the hook's suite, both plugin validations and the strict site build, run at
      the same time and recorded with their commit; `--changed origin/main` on the branch itself
- [x] `/minnel:premerge`, thorough, since the branch changes a hook and a script
- [x] Delete the three shipped items and the doctor's from the backlog
- [ ] After the merge, in a signed-in browser: the form opens from the README's link, and the
      template chooser still offers a blank issue. Submit nothing
- Acceptance: every Definition of Done item holds, with no Critical finding outstanding. Pushing
  and merging wait for the maintainer.

## Stage 5 — a shorter scaffold   [done]

On a second branch, after watching a newcomer's setup.

Suggested model: Opus 5.6. It is a design choice, and a skill step with many branches.

- [ ] Write down what the newcomer hesitated on or skipped, in general terms, and settle the
      question list from it. Starting guess, to be overturned: ask for the description (1), the
      language (3), any command it couldn't find (2) and whether a person also reviews (9)
- [ ] One message: those questions, then the defaults it will use for the rest, so any can be
      changed before a file is written. "Ask me everything" gives today's 14. Nothing that
      installs a hook, relaxes a guard or runs a command after each edit is ever a silent default
- [ ] End the report with the next step, `/minnel:plan`, after the placeholders
- [ ] List every combination and its outcome under Deviations before the review, as
      `.claude/rules/plugin-skills.md` asks: each default, a file present, absent or kept
      elsewhere, a name in `$ARGUMENTS`, a second run after either form
- [ ] Update the summaries: the skill's description, `docs/plugin.md`'s step 1, `README.md`,
      `docs/index.md`, `plugin/README.md`, changelog — files: those and
      `plugin/skills/scaffold/SKILL.md`
- Acceptance: live runs in an empty repository, one with a manifest and history, and one with its
  own `CLAUDE.md` each ask at most five questions, and write the same files as today's scaffold
  does with its defaults accepted. Then its own `/minnel:premerge`.

---

## Challenge

- **Nobody is arriving, so why polish the entrance?** It won't bring anyone. But the first
  visitors are few, and a surprise prompt on every repository's `git push` could lose one. Stages
  1 to 3 are small. Stage 5 is the costly one, so it waits for evidence.
- **Is Stage 1 a newcomer's problem?** No. It is here because Stages 2 and 3 edit the files it
  checks. If it runs long, cut the per-check report and keep the file list and exit code.
- **Holes closed in the criteria:** the "Last updated" check would have failed any branch older
  than a day; a report kept apart from the gates could claim checks that never ran; "easy to undo"
  is now a word-for-word run; and the form can't be fully tested until it is on `main`, so that
  check is listed as after the merge.
- **Left open:** one watched setup is one person's opinion. Stage 5 keeps the full set of
  questions on request, so a wrong cut costs an answer, not a feature.

## Verification

Stage by stage as above. End to end, before the merge: in a scratch repository with a separate
`CLAUDE_CONFIG_DIR`, follow the new README from trial to removal, using a copy of the branch's
`plugin/` through a scratch marketplace, and compare what is left with the doc.

---

## Deviations
- 2026-12-30, Stage 1 — `--changed` doesn't need `jq`, which the plan listed as a reason not to
  run: it hands each file to the script as an argument, not as JSON.
- 2026-12-30, Stage 1 — `minnel:test-writer` wrote the cases on Sonnet 5.6 before the mode
  existed: 18 passed, 53 failed, each for the missing mode. Nine more pin the mutants that
  survived. The 80 cases pass under `sh` and `dash`, and with mawk and gawk as `awk`, on macOS.
- 2026-12-30, Stage 1 — the hook's output and exit code through JSON are the same as `main`'s for
  all 157 tracked files, and for the 145 text files with a fault of each kind seeded.
- 2026-12-30, Stage 1 — at `0da10bc` with base `b696cd2`, it reads 17 files and reports the two
  faults that reached `main`, and nothing else.
- 2026-12-30, Stage 1 — mutants of the hook, each run through its suite: 36, of which 13 survived
  at first and have cases now, and one survives. That one drops the `sort`, which only sets the
  report's order. Lines with no case: the two messages for a `git` that fails part-way and the one
  for a check that doesn't finish, which no input reaches, and the terminal test on standard
  input, which stops a run by hand waiting for input.
- 2026-12-30, Stage 1 — `/minnel:accept` found the finding header printed the edited file's path
  with `echo`, as it had before the branch. It uses `printf` now.
- 2026-12-30, Stage 2 — probes on Claude Code 2.1.358, CLI, macOS, with a scratch plugin and its
  own `CLAUDE_CONFIG_DIR`. Where it loads: local scope in the main checkout, a subfolder, a `git
  worktree` outside it and a `claude --worktree` session; project scope only in the folder it was
  installed in, and in a worktree once `.claude/settings.json` is committed; user scope
  everywhere. Outside git, a local install loads in its own folder and no subfolder.
- 2026-12-30, Stage 2 — what changes: local writes `.claude/settings.local.json`, which Claude
  Code doesn't add to an ignore file; project edits `.claude/settings.json`; each adds the
  marketplace to the user settings. `disable` sets the key to `false` and keeps the install.
  `uninstall` deletes the key and leaves `{"enabledPlugins":{}}`, the marketplace, the cache, and
  entries that sessions in worktrees wrote; the data folder goes with the last entry. `marketplace
  remove` deletes every entry in every repository and the data folder, and keeps the cache and
  other repositories' keys.
- 2026-12-30, Stage 2 — user-scope hooks don't run before the folder is trusted: an interactive
  session stops at the trust prompt first. A `-p` run has no prompt and runs them.
- 2026-12-30, Stage 2 — not probed: a session after `EnterWorktree`, which needs a signed-in model
  call, and anything in the desktop app.
- 2026-12-30, Stage 2 — the backlog's fix for the doctor, a reinstall at local scope, would have
  done harm. The first local entry listed for the repository sets the version everywhere in it,
  and a reinstall puts the current one last. The update command does move the first one, so the
  doctor now checks that entry and keeps the update advice.
- 2026-12-30, Stage 2 — found at first for project scope too, and fixed here once the maintainer
  asked: the reinstall that 0.27.0 advises left 1.0.0 loading behind a stale worktree entry.
- 2026-12-30, Stage 2 — acceptance: the trial command, the scaffold's files and the removal
  commands, read out of the docs and run with GitHub's address redirected to a copy of this
  branch, left what the removal section lists. The scaffold itself needs a signed-in session, so
  its files were copied from its templates by hand; its run belongs to Stage 4.
- 2026-12-30, Stage 2 — acceptance: with an older local entry of a worktree, a subfolder or a
  deleted worktree listed first, the doctor's command cleared its own warning against the real
  CLI. The update skips the marketplace refresh when one ran moments before, so the test aged that
  date.
- 2026-12-30, Stage 2 — `minnel:test-writer` wrote the doctor's cases before the change: ten lines
  failed, one of them an existing case that pinned the old belief about a worktree's local entry.
  Four more pin mutants that survived. Those runs also found a loop that never ended on a folder
  name with no slash, and a test that was always true; both are fixed.
- 2026-12-30, Stage 2 — mutants of `doctor.sh`: ten by hand, nine caught. The survivor swaps an
  empty path for the home folder, which isn't in the repository either, so nothing changes.
  `mutate.sh --added` from the merge base: 34 added lines, 33 caught and one timed out, which
  counts as caught: it empties the loop that looks for a surviving parent, so the loop never ends.
- 2026-12-30, Stage 2 — on this commit's tree: `all-awks.sh` passes 823 cases under awk 20200816,
  mawk 1.3.4 20260302 and gawk 5.4.2 on macOS; `claude plugin validate plugin` and `claude plugin
  validate .` pass; `uv run zensical build --strict` finds no issues.
- 2026-12-30, Stage 2, second round — one rule covers every scope, probed on 2.1.358 in the CLI.
  Of the user-scope entry and the project- and local-scope ones whose folder is in the repository,
  the first listed sets the version everywhere in it. An old project entry beat a current local
  one and the reverse; a user-scope one listed first beat an older project one. An update at that
  entry's scope moves it. `claude plugin list --json` says `enabled: false` in a folder that
  doesn't load the plugin. The local-scope rule above holds only when no entry of another
  scope is listed first, so one doctor rule replaces the two.
- 2026-12-30, Stage 2, second round — acceptance: the doctor's command cleared its own warning
  against the real CLI with a worktree's, a subfolder's and a deleted worktree's project entry
  first, and with a project entry ahead of a local one and the reverse.
- 2026-12-30, Stage 2, second round — `minnel:test-writer` changed the cases first: 31 failed,
  each for the old rule. It removed the cases for the reinstall advice and for the main checkout's
  entry deciding, which the probes show to be wrong.
- 2026-12-30, Stage 2, second round — mutants of the new `doctor.sh`: 13 by hand, all caught.
  `mutate.sh --added` from the merge base: 37 added lines. One timed out and counts as caught (the
  emptied loop again), two that survived have a case now, and one survivor replaces a no-op with a
  no-op. These replace the results above for that script.
- 2026-12-30, Stage 2, second round — on this commit's tree: `all-awks.sh` passes 812 cases under
  the same three awks; both plugin validations pass; the strict site build finds no issues.
- 2026-12-30, Stage 2, second round — not retested: the desktop app, whose worktree sessions
  loaded the user-scope version on 2.1.332. The plugin doc gives that with its date.
- 2026-12-30, Stage 3 — the form parses, and a script holding the keys and rules of GitHub's form
  docs (read that day) finds no errors in it. The script caught five broken copies: an unknown
  attribute, a repeated id, a bad type, a missing name and an option YAML reads as false.
- 2026-12-30, Stage 3 — GitHub's docs don't say what happens to blank issues with no `config.yml`,
  so that joins the check after the merge. If the chooser drops them, add the file.
- 2026-12-30, Stage 3 — on this commit's tree: the strict site build finds no issues.
- 2026-12-30, Stage 4 — live runs in a signed-in CLI, Claude Code 2.1.358, on a clone of
  `ac4ec3b`. The consistency hook reported a US spelling seeded with `Edit`, and Claude passed it
  on. The doctor printed its new lines: this folder's project entry decides nothing, the
  user-scope one is listed first.
- 2026-12-30, Stage 4 — the scaffold, in a small Python project with a trial install: it asked its
  14 questions, took "all", and wrote `CLAUDE.md`, `CHANGELOG.md`, the backlog, the two folder
  READMEs and the Definition of Done. The doc's two removal commands then left those files
  unchanged, and `.claude/settings.local.json` with an empty `enabledPlugins`, as the doc lists.
  The scaffold ran with `--plugin-dir`, and the install and removal in a separate config folder,
  since a separate one can't use the sign-in.
- 2026-12-30, Stage 4 — without a person to ask, the scaffold couldn't write under `.claude/` in
  `acceptEdits` mode, and said so. The same session finished in auto mode.
- 2026-12-30, Stage 4 — on `ac4ec3b`: `all-awks.sh` passes 812 cases under awk 20200816, mawk
  1.3.4 20260302 and gawk 5.4.2, on macOS; the hook's suite passes its 80; both plugin validations
  pass; the strict site build finds no issues. `--changed origin/main` reads 16 files: 12 ok, none
  with findings, and 4 no check covers (the hook, its suite, the workflow and the issue form).
- 2026-12-30, Stage 4 — `/code-review high` on `4d55d14..0e01105`, two findings fixed before the
  reviewer ran. The doctor worked out the deciding entry again for every entry: with 30 other
  repositories' installs it took 10.2 s and now takes 0.5 s, with a stub CLI. `--changed` passed a
  branch that deleted one half of an appendix and plugin pair; a deleted file the drift check
  watches now gets that check.
- 2026-12-30, Stage 4 — mutants of those two fixes: 3 of the doctor, all caught, and 11 of the
  hook, of which 3 survived at first and have cases now. `mutate.sh --added` on `doctor.sh` from
  the merge base: 38 added lines, 35 caught. One timed out and counts as caught (the emptied loop
  again); one survivor replaces a no-op with a no-op, and the other drops the reset of `here` and
  `asked`, which only a variable exported under those names would show. The hook's mutants from
  Stage 1 stand: the lines they change are the same, though some moved into a function.
- 2026-12-30, Stage 4 — with those fixes, on this commit's tree: `all-awks.sh` passes 814 cases
  under the same three awks; the hook's suite passes its 92 under `sh` and `dash`; both plugin
  validations pass; the strict site build finds no issues. Against the real CLI, the doctor's
  command again cleared its warning with a worktree's project entry ahead of a project and of a
  local one.
- 2026-12-30 — review: thorough, 4d55d14..483ad71, 493 s, 164,422 tokens, 4 Suggestions
  - Suggestion · .claude/hooks/docs-consistency.sh · a file untracked but kept goes unreported
  - Suggestion · docs/plugin.md · a trial turned off stays off after the move
  - Suggestion · .claude/rules/definition-of-done.md · the root rule has no `--changed` exception
  - Suggestion · docs/plugin.md · removing `commit-msg` missed two of its folders
- 2026-12-30, Stage 4 — the first suggestion is stated as a limit in the hook's header, not fixed:
  it needs a file untracked and ignored in one branch, and git no longer lists it.
- 2026-12-30, Stage 4 — after the merge, GitHub's API says blank issues are still on, so no
  `config.yml` is needed, and GitHub's preview of the form on `main` shows all five questions, the
  first two required. That step stays unticked: the form's own page needs a sign-in, and no
  check of it was recorded when the plan closed.
- 2026-12-30, Stage 5 — cut, with none of its steps done. No newcomer's setup had been watched,
  and the maintainer chose to release 0.28.0 without it. The backlog item points here for the
  starting question list and the acceptance criteria.

## Decisions
- 2026-12-30, Stage 2 — recommend local scope — because it loads in worktrees and subfolders and
  edits no tracked file.
- 2026-12-30, Stage 2 — go from a trial to user scope with `marketplace remove` and a new install
  — because `uninstall` leaves worktree entries that keep an old version loading.
- 2026-12-30, Stage 1 — `--changed` takes its root from the current directory, with no check
  against the session's folder — because a person or a skill runs it in the checkout they mean,
  and it only reads.
- 2026-12-30 — recommend local scope for a first try, if it loads in a worktree — because Claude
  Code's docs recommend it for one repository and it leaves tracked files alone.

## Corrections
