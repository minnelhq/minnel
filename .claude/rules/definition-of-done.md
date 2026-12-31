---
paths:
  - "*.md"
  - "**/*.md"
  - ".claude/**"
  - "/mkdocs.yml"
  - "/pyproject.toml"
  - "/uv.lock"
  - ".github/**"
  - "plugin/**"
  - ".claude-plugin/**"
---

# Definition of Done

<!-- Adapted from methodology Appendix E for this docs repo: the Markdown has no build/test/lint
     step, so the bar is consistency and review rather than a green suite, and the plugin adds its
     own item below. Deliberate divergence. -->

A change is not done until ALL of these hold. Do not report a task complete until you have
checked each one and can say which evidence confirms it. The Markdown source has no build, test
or lint step; the bar is consistency and review, not a green suite. The plugin has its own item.
(The doc site is an optional publish build — see the site-build item below and ADRs 0002 and
0003.)

- [ ] **British English throughout** — spelling, ISO `YYYY-MM-DD` dates, `£`/`€` before figures.
- [ ] **Internal consistency** — every `§N` cross-reference and appendix letter (A–R) touched
      by the change resolves to the right target; nothing dangling or mis-lettered. When a
      number or letter moved, every reference to it moved too.
      `.claude/hooks/docs-consistency.sh --changed origin/main` reads every file the branch
      changed, edits made through `Bash` included, and names the checks each one got. Fix each
      finding or say why it stands, and don't call a file it lists as `none` checked.
- [ ] **No contradiction or duplication** — new guidance does not conflict with, or silently
      restate, what another doc already says. When the change corrects a name or claim,
      `git grep` its old wording and fix every copy, or say why one stays. Grep the stance as
      well as the words, since prose paraphrases it ("user-only", "only you run").
- [ ] **Links and paths resolve** — intra-repo references point at files that exist.
- [ ] **Nothing personal in tracked files** — no secrets, keys, personal endpoints or
      machine-specific paths, and no pointer to the gitignored local-notes folder.
- [ ] **Descriptive claims are true** — CHANGELOG lines, README statements, doc-to-doc pointers,
      and prose file paths match the *current* contents they describe, not merely resolve as links.
      Open what a claim describes while writing the claim: review keeps catching claims written
      from memory of a file. Take a number in a claim (a count of places, sentences or cases)
      from a command's output, not from reading.
- [ ] **CLAUDE.md stays lean** — if it was touched, it has not accreted rules that belong in
      `docs/` or `.claude/`.
- [ ] **CHANGELOG.md `[Unreleased]` updated** if the change is user-facing. For a methodology
      whose docs are the product, that is most guidance changes — internal churn aside.
      Corrections to content still in `[Unreleased]` fold into its existing entry.
      A change to a scaffold template adds to the `**Project files to change:**` line that
      `CLAUDE.md`'s Changelog convention describes, or says why existing projects don't need it.
- [ ] **Doc-site build (when touched)** — if the change edits `mkdocs.yml`, `pyproject.toml`,
      `uv.lock`, `.github/workflows/docs.yml`, or a published doc (anything under `docs/` except
      the working artefacts `exclude_docs` lists in `mkdocs.yml`, such as `backlog.md`, `plans/`
      and `design/`), `uv run zensical build --strict` completes cleanly. See ADRs 0002 and 0003.
- [ ] **Plugin (when touched)** — if the change edits `plugin/` or `.claude-plugin/`,
      `plugin/scripts/tests/all-awks.sh` passes (it runs `guards.sh` and `commit-msg.sh` under
      each installed awk; CI covers mawk and gawk, so install them to check before a push, and
      report a `skip` line as unchecked, not as a pass), and `claude plugin validate plugin` and
      `claude plugin validate .` pass. Warnings are allowed only where `main` gives them too.
      CI also runs the suites under the older mawk of Ubuntu 24.04; `CONTRIBUTING.md` says how to
      reproduce a failure there.
      A new hook, guard or other plugin script gets a paragraph in its appendix saying how to
      copy and wire it without the plugin, unless it acts only on the plugin's own install or
      releases, as `doctor.sh` and `update-check.sh` do, or only on Claude Code's own folders
      across projects, as `memory-folders.sh` does; `docs/appendices/README.md` then says it
      ships only with the plugin.
      Each behaviour a guard, hook or plugin script (not the tests) gains has a `guards.sh` or
      `commit-msg.sh` case that fails when the behaviour is removed. A behaviour is what a
      comment in the script, a doc or a commit message says it does, including a hook's matcher
      and timeout in `hooks/hooks.json`. A defensive line nothing claims (an environment
      setting, a fallback) needs a case, or a one-line reason in the mutant list described
      next. The author checks each with `plugin/scripts/tests/mutate.sh` and lists the mutants,
      their results and those reasons in the plan's Deviations (the PR description when there
      is no plan); the reviewer adds only mutants that list leaves out.
      Before the review, and again after each fix to a script, the author also runs
      `mutate.sh --added <merge base> <script>` on each script the branch changes, the consistency
      hook included. It deletes each added line in turn, and changes the patterns and statements
      inside it. Every survivor gets a case or a reason in the same list; one reason may cover
      several survivors.
      A reason that rests on how a tool behaves (what `find` prints, when `grep` stops reading)
      names the probe that showed it and the system the probe ran on.
      A new hook, or a change to what one prints, gets one live run in a Claude Code session,
      recorded with the Claude Code version in the plan or PR description: in the CLI, and in
      the desktop app too when the output is meant for the user. The suites stub Claude Code, so
      only a live run shows where the output lands. `CONTRIBUTING.md` says how to make the edited
      copy the one that runs, in each app.
      A skill step that branches has its combinations and their outcomes listed in the plan's
      Deviations (the PR description when there is no plan) before the review, as
      `.claude/rules/plugin-skills.md` says.
      Leave `plugin.json`'s `version` alone outside a release commit (see the Release item).
- [ ] **Release (when cutting one)** — `plugin/.claude-plugin/plugin.json`'s `version` equals the
      new CHANGELOG version (ADR 0004). Installs stay on the cached copy until it changes, so a
      release that leaves it alone ships no plugin change. Raise it in the release commit, not
      before: once the marketplace is refreshed, `claude plugin update` would move installs to
      unreleased work. Before the cut, check what `docs/methodology.md`, `docs/field-notes.md` and
      `docs/plugin.md` say about Claude Code against its changelog since the last release.
      After the merge, an annotated tag `vX.Y.Z` sits on the merge commit and a GitHub Release
      published from it carries the version's changelog section as its notes.
      Report this part as *pending* until the merge. Once the tag is pushed, run
      `/minnel:doctor` and give the maintainer each WARN about the plugin's version with the fix
      it names (an update command with its `--scope` and the folder it names, or a refresh of the
      synced copy), rather than recalling which scope a bare update picks.
- [ ] **Hook and guard scripts safe (when touched)** — no unquoted expansions and no injection via
      tool input; paths inside the plugin use `${CLAUDE_PLUGIN_ROOT}` and hook commands
      `$CLAUDE_PROJECT_DIR`, each quoted (`"$CLAUDE_PROJECT_DIR"/...`) so a path with a space
      still runs. A script that takes its root from the input's `cwd`, the current directory or
      an edited file's checkout uses it only when it shares the `--git-common-dir` of the folder
      the session started in (`$CLAUDE_PROJECT_DIR` in a hook, an argument in a skill's script), and
      `guards.sh` has cases for a worktree, an unrelated repository, a project that isn't one and
      a project in a subfolder.
      A read-only mode a person runs by hand, such as `docs-consistency.sh --changed`, may use the
      current directory's checkout without that comparison.
      A change to the consistency hook passes `.claude/hooks/tests/docs-consistency.sh`.
      Tool input, and text read from a file, is printed with `printf '%s\n'`, never `echo`.
- [ ] **CI workflows (when touched)** — `.github/workflows/*.yml` grant least-privilege
      `permissions`, and any publish or deploy step is gated as the docs say (the Pages deploy
      runs on a push to `main` or a manual run on `main`, never on a pull request; ADR 0005).
- [ ] **`minnel:code-reviewer` subagent run on the final branch diff before merge**, with no
      Critical findings outstanding, as `/minnel:premerge` and the working agreement in
      `.claude/rules/working-agreement.md` say (that file names a trivial branch). Until the
      branch is ready to merge, report this item as *pending*, not FAIL. Before it runs, record
      each command this list names that you ran (all-awks, the validations, the site build) with
      its result and the commit it ran on (for a run made before committing, the commit that holds
      that tree; a record committed with that tree says "this commit"), in the plan's Deviations
      (the PR description when there is no plan): the reviewer cites a record whose files haven't
      changed since, rather than run the command again. Give a reviewer run's range as
      `<commit before its first>..<head>`, so the range includes the first commit.
- [ ] **Active plan in `docs/plans/` advanced** if one is live (stage, ticked steps, deviations).

If any item cannot be met, stop and say so rather than working around it.
