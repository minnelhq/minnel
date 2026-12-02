# Plan: 0.13.0   (approved 2026-12-02)

**Status:** done (2026-12-02) — `/minnel:doctor` shipped, Claude runs `/accept` and corrections
have one owner; the reviewer's re-run skip joined after review, and the diagram's GitHub check
ran after the push.

## Goal
Ship the backlog's 0.13.0 and 0.14.0 items with the two small Unscheduled fixes: `/minnel:doctor`;
Claude runs `/accept`; `/wrap` and `/retro` share the corrections question, with a cadence
diagram; reviewer memory notes capped; the re-run rule stated once; triage recounts figures;
Appendix B's wiring note; the tests-symlink guard fix. A minor release: four `feat` items.

## Out of scope
- The `PostToolUse` check hook (feat, effort M) and everything under Later.
- A new appendix letter for `/doctor`: like `/minnel:scaffold`, it is plugin-only and lives in
  `docs/plugin.md`, since it inspects the plugin's own install.
- Cutting 0.13.0. The maintainer cuts releases.

---

## Stage 1 — small fixes   [done]
- [x] `/minnel:triage` step 3: recount any figure a *why now* states (copies, lines, notes)
      against the files before keeping or writing it — files: `plugin/skills/triage/SKILL.md`,
      Appendix P
- [x] Appendix B says how to copy and wire `tests-dir-guard.sh` without the plugin, as Appendix C
      does for `plan-recovery.sh` — files: `docs/appendices/subagents.md`
- [x] `tests-dir-guard.sh` refuses a write whose target resolves, through a `tests/` symlink,
      outside the repository — files: `plugin/scripts/tests-dir-guard.sh`, a `guards.sh` case,
      Appendix B's prose if it describes the check
- [x] CHANGELOG `Fixed` lines; delete the three backlog items
- Acceptance: the skill and Appendix P bodies match; all-awks passes, the symlink case failing
  with the fix reverted; `sh -n` and `bash -n` are clean; both plugin validations pass.

## Stage 2 — the reviewer's re-run rule, stated once   [done]
- [x] Recount the copies first: the backlog names six (the working agreement, the template, §7,
      Appendix A, the plugin agent's description); also check Appendix E's DoD line and the
      repository's `add-section` skill
- [x] The rule's home is the `code-reviewer` agent's `description` (plugin agent and Appendix A,
      identical), shortened to one sentence: run once on the final branch diff before merge;
      re-run on the new commits only after a Critical fix, a Warning fix to code or published
      docs, or commits that aren't fixes for its findings
- [x] Elsewhere, one clause pointing to it: §7 keeps the why (the only second reader, trivial
      branches named in advance) and drops the conditions; the template and this repository's
      working agreement say to re-run it as its description says — files:
      `docs/methodology.md`, `templates/CLAUDE.template.md`, `docs/appendices/subagents.md`,
      `plugin/agents/code-reviewer.md`, `.claude/rules/working-agreement.md`, any other copy
- [x] CHANGELOG `Changed` line; delete the backlog item
- Acceptance: a grep finds the conditions only in the agent's description and Appendix A; the two
  descriptions are identical; validations pass; `zensical build --strict` is clean.

## Stage 3 — Claude runs `/accept`   [done]
- [x] Drop `disable-model-invocation` from `/accept`; its description says to run it before
      reporting a stage or change done; reword the body's "you will not do this for me unless
      asked" — files: `plugin/skills/accept/SKILL.md`, Appendix K
- [x] The plan-recovery line asks for the check before the stage is marked done, worded to hold
      with and without the plugin's prefix — files: `plugin/scripts/plan-recovery.sh`, its
      `guards.sh` cases, Appendix C if it quotes the line
- [x] §10's "who drives" test becomes side effects and timing: rituals that write, commit or
      depend on when you run them stay user-only; Claude may run a read-only check whose due point
      the plan shows. Counts of "six rituals" follow, and `docs/plugin.md`'s user-only paragraph
      and table row split `/accept` out
- [x] CHANGELOG `Changed` line; delete the backlog item
- Acceptance: all-awks and validations pass; `zensical build --strict` is clean; no claim remains
  that every ritual is user-only; a headless `claude -p --plugin-dir plugin` session asked to
  finish a stage runs `/minnel:accept` without being told to (a deviation if it can't be shown).

## Stage 4 — one owner for "corrected twice", and the cadence diagram   [done]
- [x] `/wrap` records the session's corrections in the plan (a dated `## Corrections` list, no
      fixes proposed); `/retro` reads that list across the plan's sessions, proposes fixes, then
      prunes the entries it acted on — files: `plugin/skills/wrap/SKILL.md`,
      `plugin/skills/retro/SKILL.md`, Appendices L and N, Appendix D's skeleton, §9
- [x] A Mermaid diagram beside §10's ritual table: four cadences (task, session, plan, release),
      with `/accept` Claude-run; `layout: dagre`, top to bottom, under about 300 px wide
- [x] CHANGELOG `Changed` and `Added` lines; delete the backlog item
- Acceptance: skill and appendix bodies match; validations pass; `zensical build --strict` is
  clean; the diagram checked on the built site, then on GitHub at desktop width and 375 px once
  the branch is pushed.

## Stage 5 — cap the reviewer's memory notes   [done]
- [x] The reviewer's memory guidance: split or trim a note past about 60 lines, beside "prefer
      extending a note" — files: `plugin/agents/code-reviewer.md`, Appendix A (bodies match), and
      §1 or §7 where memory hygiene is described
- [x] Apply it to this repository's reviewer notes (recount first), keeping every rule a note holds
- [x] CHANGELOG `Changed` line; delete the backlog item
- Acceptance: no note in `.claude/agent-memory/minnel-code-reviewer/` is past 60 lines; the agent
  and Appendix A bodies match; validations pass.

## Stage 6 — `/minnel:doctor`   [done]
- [x] Confirm the inputs against the installed Claude Code first: `claude plugin list --json
      --available` (installed version and scope per entry, the marketplace's latest) and how a
      project-scope entry names its project path
- [x] `plugin/scripts/doctor.sh`, POSIX sh, read-only, exits 0, root taken as `config-audit.sh`
      takes it: a `code-reviewer` agent in `.claude/agents/` or `~/.claude/agents/` that shadows
      the plugin's; the DoD and working agreement found, and the agreement's file has no `paths:`;
      `.claude/agent-memory` ignored by git; `jq` on `PATH`
- [x] `plugin/skills/doctor/SKILL.md` runs the script, then reads the CLI's JSON for the version
      at each scope against the latest and for project entries whose path is gone, and reports
      OK or WARN with the fix for each. No `disable-model-invocation`: it is read-only and not
      bound to a moment
- [x] Tests in `plugin/scripts/tests/doctor.sh` (fixture repos, a stubbed `claude` on `PATH`),
      run by `all-awks.sh`
- [x] `docs/plugin.md`, the plugin README and §10's skill count; CHANGELOG `Added` line; delete
      the backlog item
- Acceptance: all-awks passes, each case failing with its check reverted; `sh -n` is clean;
  validations pass; `zensical build --strict` is clean; one run here and one in a scratch
  repository with a shadowing agent, recorded in Deviations.

## Stage 7 — review   [done]
- [x] `minnel:code-reviewer` on the branch diff, findings fixed, Definition of Done walked
- Acceptance: no Critical finding outstanding; every DoD item has its evidence.

---

## Deviations
- 2026-12-02, Stage 2 — the recount found the template pair as two identical files
  (`templates/` and the scaffold's copy), so six files held the conditions, as the backlog said.
  The working agreement keeps one repository-specific gloss: what "code" and "published doc"
  mean here.
- 2026-12-02, Stage 3 — the headless check ran in a scratch project with one current stage and an
  untracked script: `claude -p` with `--plugin-dir plugin`, asked to "wrap up the stage", on
  Claude Code 2.1.332. The SessionStart line carried the accept reminder, and Claude invoked
  `minnel:accept` without being named it, then reported the stage not done with each item's
  evidence. The repository's consistency hook (Check E) required the key on every plugin skill;
  it now names the skills §10 lets Claude run.
- 2026-12-02, Stage 4 — a first draft grouped each cadence in a Mermaid subgraph, and on the built
  site the arrows crossed the subgraph titles; the diagram now names the cadences on its edges.
  Checked on the built site (Mermaid 12.3.0) at 375 px and 1280 px, then on GitHub once the branch
  was pushed: legible whole at 1280 px; at 375 px drawn whole, but GitHub's zoom buttons cover the
  right half of the `/release` node, left as it is. Also fixed: §2's Accept row still said Claude
  won't check the Definition of Done.
- 2026-12-02, Stage 5 — the recount matched the backlog: 683 lines in 13 files, three past 60
  (147, 124 and 76). They became nine notes, the longest 59 lines; the total rose to 773 with the
  new headers. Facts this branch changed (Check E's exemption list, Appendix B's wiring note, the
  tests/ symlink case, `/accept`) were corrected as they moved.
- 2026-12-02, Stage 6 — `claude plugin list --json --available` lists only plugins not installed,
  with no version, so the latest release comes from the marketplace repository's `v*` tags
  (`git ls-remote`), with `MINNEL_LATEST_VERSION` to skip the lookup. The script does every check,
  the CLI's JSON included, so the skill only runs it and explains. Its cases went into `guards.sh`
  beside the other plugin scripts' rather than a new test file; eleven mutations, one per check,
  each failed a case. Run here, it found a project-scope entry for a removed worktree; run in a
  scratch repository with its own `code-reviewer` agent and ignored agent memory, it warned on
  each. Check E's exemption list gained `doctor`.
- 2026-12-02, Stage 7 — the review (about nine minutes) found one Critical: no case covered
  doctor.sh's root switch, so removing it or making it unconditional left the tests green. Cases
  for a worktree and an unrelated repository now fail under each mutation. Fixed its three
  Warnings: the changelog line and Check E's comment name `doctor` beside `accept`, ADR 0004 and
  `docs/plugin.md` no longer say every ritual is user-only, and the plan skeleton names rituals by
  role, since its scaffold copy reaches projects that run them as `/minnel:…`. Also taken: `/wrap`
  lists corrections in its closing message when no plan is active, `/retro` leaves an archived
  plan's entries as a record, `/accept`'s description skips trivial changes, §3 lists the
  Corrections section, and two formatting fixes. Not taken: rewording the diagram's `/accept`
  node, and reading `CLAUDE_CONFIG_DIR` in the doctor.
- 2026-12-02, Stage 7 — the re-run on the fix commits (about three minutes) closed the Critical
  and the three Warnings. Its one Suggestion, taken: the changelog and the skeleton comment said
  `/retro` prunes settled corrections unconditionally, though it now prunes only an active plan's.
- 2026-12-02, Stage 7 — after the PR opened, `docs/plugin.md`'s starting-points paragraph was
  corrected: `/triage` has run here several times, and the bash and git guards have run since
  0.4.0 (a1cce77). A review scoped to that commit (about 75 seconds) found one Warning, the
  test-directory guard dropped from the list without a word, and one Suggestion, a pronoun that
  read as 0.4.0; f2df6a2 fixed both with the reviewer's wording.
- 2026-12-02, Stage 7 — the backlog item that came out of that, skipping a re-run when the new
  commits would count as a trivial branch on their own or a Warning fix to prose takes the
  reviewer's wording verbatim, joined this release at the maintainer's request: two sentences in
  the reviewer's description and Appendix A, and the changelog's re-run line. Its scoped review
  (about two minutes) found two Warnings: the first draft let a trivial-looking Critical fix skip
  its re-run, and let a verbatim code fix skip one too. Both took the reviewer's wording, with its
  two Suggestions (the changelog's pronoun, a Decision for the grown scope).

## Decisions
- 2026-12-02 — the 0.14.0 items and the two small Unscheduled fixes ship in 0.13.0 — because the
  maintainer chose one release over two at planning.
- 2026-12-02 — the re-run rule lives in the reviewer's description, and the other places point to
  it — because the description ships to every adopter and is what Claude reads when choosing
  the agent.
- 2026-12-02 — `/doctor` is plugin-only, with no appendix letter — because it checks the plugin's
  own install, as `/minnel:scaffold` is plugin-only.
- 2026-12-02 — `/doctor` reads versions and install entries through the CLI's JSON, not
  `installed_plugins.json` — because that file's format is internal to Claude Code.
- 2026-12-02 — no reviewer re-run after f2df6a2 — because it applied the reviewer's own wording
  to one paragraph; the maintainer's call.
- 2026-12-02 — a third Unscheduled item, the re-run skip, ships in 0.13.0 as a fifth `feat`, so
  the Goal's scope grew after review — because the maintainer asked for it once it was logged.
