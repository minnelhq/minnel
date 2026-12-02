# Plan: 0.15.0   (approved 2026-12-02)

**Status:** done (2026-12-02) — reviewer re-runs are capped and cite recorded runs, the docs say
which plugin copy loads when two share a name, and the doctor reports the copy that runs. The
doctor item joined after Stage 2.

## Goal
Ship the backlog's three 0.15.0 items. First, cut what a review costs: the reviewer accepts the
author's recorded command runs instead of re-running them, and re-runs on a branch are capped.
Second, find by test how Claude Code picks between two plugins of the same name (an
account-synced copy against a local install in the desktop app; `--plugin-dir` against an enabled
install in the CLI) and write it into the plugin doc and CONTRIBUTING. Third, make
`/minnel:doctor` report the copy that runs, not only the local installs. A minor release: one
`feat`, two `fix`, plus the three `fix` lines already under Unreleased.

## Out of scope
- The Unscheduled items and everything under Later.
- Measuring the saving. The 0.15.0 retro compares review runs and time against 0.14.0's six.
- Changing `/accept` to write its evidence to a file.
- Cutting 0.15.0. The maintainer cuts releases.

---

## Stage 1 — the reviewer's cost   [done]
- [x] Description (Appendix A and `plugin/agents/code-reviewer.md`, identical; Check E compares
      them): a Critical fix always gets a re-run on the new commits; Warning fixes that change
      code or published docs, and commits that aren't fixes, get one re-run at most between
      them on the branch; the trivial-branch and verbatim-wording skips stay. After the cap, the
      author checks fixes against their findings
- [x] Body, the Definition of Done bullet: run a command an item names only when the author's
      recorded run is missing, or the files that command checks changed after the commit the
      record names (`git diff <commit> HEAD -- <paths>`); otherwise cite the record
- [x] This repo's DoD: the author records each command run (suite, validation, build) with its
      commit in the plan's Deviations, or the PR description when there is no plan, beside the
      mutant list it already records there
- [x] Re-read the pointers for agreement, changing only what now misreads: §7's review bullet,
      the working agreement, the template pair (`templates/CLAUDE.template.md` and the
      scaffold's copy), `.claude/skills/add-section`, the DoD review item
- [x] Update the reviewer's memory note on review-cadence carriers to the new shape
- [x] CHANGELOG `Changed` line; delete the backlog item
- Acceptance: `git grep "Run the commands an item names"` finds no copy; the consistency hook is
  silent on each touched file; all-awks passes; both `claude plugin validate` runs pass;
  `zensical build --strict` is clean.

## Stage 2 — test how a plugin copy is chosen   [done]
No repository edits: this stage produces the facts Stage 3 writes down.
- [x] Ask `claude-code-guide` what the docs say on same-named plugins, `--plugin-dir` and
      account-synced plugins; record what they say and don't
- [x] Back up `~/.claude/plugins/installed_plugins.json`. Two scratch copies of one plugin, each
      with a `SessionStart` hook printing its own marker, from local `directory` marketplaces
- [x] Case A (CLI): both installed and enabled under one name. Which hooks run?
- [x] Case B (CLI): one installed, the other passed with `--plugin-dir`. Which runs? (This is
      CONTRIBUTING's advice for trying an edit in this repo, where `minnel@minnel` is enabled.)
- [x] Case C (desktop app): a local install of `minnel` beside the account-synced copy. Confirm
      from the app's log which one loads, and that a renamed copy sidesteps it
- [x] Remove the scratch entries, marketplaces and folders; diff the file against the backup
- Acceptance: each case records what ran, with the Claude Code and app versions, in Deviations;
  Minnel's entries match the backup.

## Stage 3 — write down how a copy is chosen   [done]
- [x] `docs/plugin.md`'s worktree paragraph: which copy the desktop app and the CLI load when two
      share a name, as tested fact with the versions
- [x] CONTRIBUTING's `--plugin-dir` paragraph: what to do so the edited copy is the one that runs
      (Case B's answer), and how to run a live check in the desktop app (rename the copy if
      Case C holds)
- [x] `git grep` the paragraph's claims for other copies (the DoD's live-run sentence included)
- [x] CHANGELOG `Fixed` line; delete the backlog item
- Acceptance: the consistency hook is silent; `zensical build --strict` is clean.

## Stage 4 — doctor reports the copy that runs   [done]
- [x] `doctor.sh`: report the version of the copy it runs from (`$PLUGIN_ROOT`'s `plugin.json`),
      and WARN when it differs from the local installs', naming an account-synced copy in the
      desktop app as the likely cause and the fix (refresh it in claude.ai's plugin settings,
      then start a new session)
- [x] Correct the comments that say a desktop-app session loads the user-scope version (lines
      77–78 and the worktree entry's message), with Stage 2's Case C
- [x] `guards.sh` cases: the running copy matches the installs; it differs; mutants listed in
      Deviations
- [x] The skill's description, `docs/plugin.md`'s doctor paragraph, and Stage 3's text if it
      names doctor; CHANGELOG `Fixed` line; delete the backlog item
- Acceptance: all-awks passes; both `claude plugin validate` runs pass; a live run of
  `/minnel:doctor` in the desktop app and in the CLI, recorded with versions in Deviations.

## Stage 5 — review and PR   [done]
- [x] `minnel:code-reviewer` on the branch diff (the installed 0.14.x description governs its
      re-runs), findings fixed, Definition of Done walked
- [x] Push `feat/release-0.15.0` and open a PR against `main` (merged as #70)
- Acceptance: no Critical finding outstanding; every DoD item has its evidence.

---

## Deviations
- 2026-12-02, Stage 1 — runs on 5687a94: all-awks passed (348 cases under awk 20200816, mawk
  1.3.4 and gawk 5.4.2, 77 seconds); `claude plugin validate plugin` and `claude plugin validate
  .` passed; `zensical build --strict` found no issues; the consistency hook was silent on each
  touched file. The pointers in §7, the working agreement, the template pair, `add-section` and
  the DoD review item still read right, so they are unchanged. No mutants: the stage changes no
  script.
- 2026-12-02, Stage 2 — the docs (`plugins/loading.md` on code.claude.com, read the same day):
  of two enabled plugins with one name, one copy's hooks run, the one "Claude Code loads first",
  which they don't define; a `--plugin-dir` copy replaces an installed one of the same name
  (changelog 2.1.74); a copy synced from claude.ai loses to a local one. They don't name the
  desktop app's local Code sessions.
- 2026-12-02, Stage 2 — Case A, CLI 2.1.334, two scratch copies of `dup` from two directory
  marketplaces, both enabled at project scope: the copy listed first in `enabledPlugins` ran,
  its `SessionStart` hook and its skill alike; swapping the two keys swapped the result.
  `claude plugin list` showed both as enabled.
- 2026-12-02, Stage 2 — Case B: a third copy passed with `--plugin-dir` ran in place of the
  installed copy, hook and skill, with one or both installed copies enabled.
- 2026-12-02, Stage 2 — Case C, desktop app 18.19841.1: its log reads `Plugin "minnel@minnel"
  exists in both remote and local. Using remote.` at every session start since 2026-11-25. This
  session runs the account-synced Minnel 0.13.0 (an `account_marketplace` entry under the
  marketplace's old name, last synced 2026-12-02T12:39Z) while the user and project installs
  are on 0.14.0, so the app matches by plugin name across marketplaces and prefers the synced
  copy, the reverse of the CLI. In the same repository the CLI lists `minnel@synced` as disabled
  and loads the local installs. The renamed-copy check was not re-run: the 0.14.0 plan's live
  run of `minnel-dev` showed a renamed copy loads beside the synced one.
- 2026-12-02, Stage 2 — not in scope, found on the way: in the desktop app `/minnel:doctor`
  reports the local installs' versions, not the synced copy that runs. `uninstall` left each
  scratch plugin's cache folder; removed by hand. `installed_plugins.json`,
  `known_marketplaces.json` and `~/.claude/settings.json` match the backup.
- 2026-12-02, after Stage 2 — the synced copy was refreshed from claude.ai's plugin settings. It
  came back as a new plugin under an account marketplace named `minnel`, on 0.14.0; the old
  `claude-code-methodology` entry is gone. `claude plugin list` read the old copy until a CLI
  session started, which synced it; the desktop app's copy refreshes at its next session start.

- 2026-12-02, before Stage 3 — this desktop session loaded the synced copy at 0.14.0 (the app's
  log reads `Using remote` at its start, 21:02:58; the synced manifest, rewritten at 21:02:52,
  lists the 20:00:14Z copy, whose `plugin.json` reads 0.14.0). A new session start fetched it.
  The doctor finding is now Stage 4, at the maintainer's request; review moves to Stage 5.

- 2026-12-02, Stage 3 — runs on 5cef458's tree (run before the commit): the consistency hook was
  silent on each touched file; `zensical build --strict` found no issues. The new paragraph sits
  after `docs/plugin.md`'s worktree paragraph, which now points to it, rather than inside it: the
  worktree paragraph's own claims (tested on scratch plugins) still hold where no synced copy
  exists. The DoD's live-run sentence points to CONTRIBUTING. `git grep` found one other copy of
  the old stance, `doctor.sh`'s comments and worktree message, which Stage 4 corrects.

- 2026-12-02, Stage 4 — runs on b935999's tree (run before the commit): all-awks passed (358
  cases under awk 20200816, mawk 1.3.4 and gawk 5.4.2, 80 seconds); `claude plugin validate
  plugin` and `claude plugin validate .` passed; `zensical build --strict` found no issues; the
  consistency hook was silent on each touched file. The check counts only the installs that
  decide what loads, so another project's entry, a gone folder and a worktree's own entry don't
  hide a mismatch. README's doctor bullet changed too; Stage 3's text names the doctor only in
  the worktree paragraph, which still reads right.
- 2026-12-02, Stage 4 — mutants, `scripts/doctor.sh`, all caught: the version read emptied; the
  append to `installed` removed; its de-duplication broken; the running version's match broken;
  each half of the list's `sed` join removed; the append moved before the deciding-entry tests;
  the worktree message's synced-copy clause removed; `installed=` initialisation removed (a case
  sets `installed` in the environment); the SKIP for a copy with no version made OK.
- 2026-12-02, Stage 4 — CLI live run, Claude Code 2.1.334, `claude --plugin-dir <scratch copy at
  0.0.1> -p "/minnel:doctor"` in this repository: the WARN named the copy, its folder and the
  installs at 0.14.0, and Claude read the folder as a `--plugin-dir` copy. The same run's update
  notice said 0.13.0 was the latest release: its cache refreshes once a day, as documented.
- 2026-12-02, Stage 4 — desktop live run, app 18.19841.1 (Claude Code 2.1.334): this branch's
  `plugin/` renamed `minnel-dev`, installed at user scope from a scratch directory marketplace,
  as CONTRIBUTING describes. In a new session `/minnel-dev:doctor` printed `OK    running copy:
  minnel-dev 0.14.0, an installed version` in its reply, between the install line and the agent
  check. Its install was the copy that ran, so the run shows OK; the WARN's text is pinned by the
  cases and the CLI run. The install, marketplace and cache folder were removed afterwards;
  `installed_plugins.json`, `known_marketplaces.json` and `~/.claude/settings.json` match the
  backup.

- 2026-12-02, Stage 5 — the first review (main to b935999) found no Critical. It re-ran the
  Stage 4 commands, since that record named no commit (W1), and they matched. W1: the record
  names b935999's tree, and the DoD says which commit a pre-commit run cites. W2: the scaffold's
  Definition of Done, its Appendix E copy and §7 ask the author to record each run with its
  commit. W3: the reviewer's description (both copies) and the carriers that say "check any other
  fix" also send new work after the last re-run to the Definition of Done. W4: CONTRIBUTING's
  desktop sentence holds only when Minnel is synced. S1: the `enabledPlugins` claim names the
  same settings file, as Case A tested. S2: a `guards.sh` case with a `synced` entry; the
  scope-filter mutant it survived is now caught. S3: the plugin doc's and plugin README's update
  steps point to the synced-copy exception. S4: CONTRIBUTING names the install command, the
  marketplace name and the doubled hooks. The plan's "account marketplace named `minnel`" stands:
  the synced manifest's `marketplaceName` is `minnel`, though the CLI lists the copy as
  `minnel@synced`.
- 2026-12-02, Stage 5 — runs on 47b6f05's tree (run before the commit): all-awks
  passed (360 cases under awk 20200816, mawk 1.3.4 and gawk 5.4.2); both `claude plugin
  validate` runs passed; `zensical build --strict` found no issues; the consistency hook was
  silent on each touched file.

- 2026-12-02, Stage 5 — the re-run (b935999 to 47b6f05), the branch's one under the cap, found
  no Critical and confirmed all eight fixes. W1: the adopter DoD (both copies) records each
  command "this list names", since the lint item follows the review item. S1: the two copies and
  §7 say which commit a pre-commit run cites, and that the record counts while the files a
  command checks are unchanged. S2: the plugin doc's and plugin README's update notes apply only
  when Minnel is synced. S3: CONTRIBUTING drops the unobserved "startup messages appear twice".
  S4: the CHANGELOG says "the last re-run"; the record above names 47b6f05, and the DoD lets a
  record committed with its tree say "this commit". The line-440 `guards.sh` case stays: it adds
  no coverage of the scope filter, but it states the running-copy result with a synced entry.
  The author checked these fixes against the findings, as the cap leaves them.
- 2026-12-02, Stage 5 — runs on this commit: all-awks passed (360 cases under awk 20200816,
  mawk 1.3.4 and gawk 5.4.2); both `claude plugin validate` runs passed; `zensical build
  --strict` found no issues; the consistency hook was silent on each touched file.

## Decisions
- 2026-12-02 — a recorded run counts until the files it checks change, not until any new
  commit — because a prose fix after the suite ran shouldn't send the reviewer back through
  the suites, which is where the 0.14.0 review spent its time.
- 2026-12-02 — the one-re-run cap covers Warning fixes and new work together; a Critical fix
  stays outside it — because a Critical is the case a second look exists for. The risk is new
  work after the cap going unreviewed; the author then checks it against the DoD.

## Corrections
- 2026-12-02 — asked which Minnel version the session ran, Claude read the local installs, not
  the account-synced copy the desktop app runs; a peer session's handover pointed it out.
- 2026-12-02 — after the release, Claude said a plain `claude plugin update minnel@minnel` would
  update the user-scope install; inside the project it updated the project-scope one, so the
  `--scope project` command given next did nothing and a third run was needed.
