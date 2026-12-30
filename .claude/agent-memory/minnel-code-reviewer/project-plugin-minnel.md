---
name: project-plugin-minnel
description: The shipped plugin (Minnel, in plugin/), the drift check pinning it to the appendices, what "ran here" means, the reviewer's own identity, and the plugin-cannot-ship-rules claim
metadata:
  type: project
---

The methodology ships as a plugin named **Minnel** in `plugin/`, listed by the root
`.claude-plugin/marketplace.json` (install `minnel@minnel`). The plugin files are the source; the
appendices keep embedded copies, and the drift check in `.claude/hooks/docs-consistency.sh` flags
drift between each pair (A, B, the three C scripts, D–H, J–N, P, Q, R, and
`templates/CLAUDE.template.md` vs the scaffold's copy; `templates/architecture.template.md` too
on feat/architecture-document-skeleton, 2026-12-23). ADR 0004 records the decisions. Install and
update mechanics are in [[project-plugin-install]]; reviewing a release cut in
[[project-release-cut-review]].

**Why:** document and plugin ship under one version and one CHANGELOG, so drift between an
appendix and its plugin file is a defect class like a dangling §N.

**How to apply:**
- **Namespacing.** Plugin skills run as `/minnel:<name>`, agents as `minnel:<agent>`. Grep tracked
  prose for bare `/scaffold`, `/plan` etc. meant as the *plugin* skill.
- **Drift-check blind spots.** Appendix H's example version headings and the prose around the
  Appendix D and G skeletons are not compared (hook header limitations), so check those by hand.
  `disable-model-invocation: true` is compared within each J–N pair and by an every-skill check
  (which skills it skips, and how to mutation-test it: [[feedback-plugin-review]]). Since
  2026-12-30 the J to R pairs compare whole files: `drop_skill_keys` is gone, and each appendix
  copy carries the plugin's `name` and `argument-hint`. A normaliser on those rows would let an
  appendix copy lose a key again.
- **Scripts with no appendix copy.** The drift check's PAIRS pairs only the three Appendix C
  scripts. `tests-dir-guard.sh`, `config-audit.sh`, `plan-recovery.sh` and `check-hook.sh` (0.14.0
  branch) have no embedded copy; Appendices B, L and C (C for both hooks) say how to wire them
  without it. `doctor.sh` is plugin-only, in `docs/plugin.md` with no letter, as `/minnel:scaffold`
  is; so is `update-check.sh`, and the DoD's Plugin item exempts both. A new plugin script: ask
  where a non-plugin adopter gets it, and whether the DoD's wiring rule is met. Recount on any new
  script: `docs/appendices/README.md` ("Four helper scripts…") and the docs-consistency.sh header state counts
  that have lagged.
- **Counts of pairs.** Prefer prose with no PAIRS count; when prose states one, count the heredoc
  rows yourself (ADR 0004's first draft miscounted).
- **"Has run here" claims** (plugin guide's "How much use each piece has had", ADR 0004, and the
  repo-setup text in `CONTRIBUTING.md` since 2026-11-25) must match what `.claude/settings.json`
  wires (`minnel@minnel` from GitHub since 2026-11-23), not what the plugin ships. The less-use
  list lives in the plugin doc and ADR 0004; a change to one strands the other.
- **Release lag.** The repo runs the published, version-pinned plugin, not the worktree's
  `plugin/`, so "ran it here" is no evidence for a plugin edit on the same branch. Before accepting
  that a guard version has had live use, check the cache's script or `installed_plugins.json`'s
  `gitCommitSha`. This applies to me too: a merged reviewer change reaches me only after a release
  and an update.
- **"Read-only" reviewer.** `memory:` turns on Read, Write and Edit (unless auto memory is off),
  and `Bash` can write anyway, so only the prompt keeps me from fixing. Re-grep for "read-only"
  near the reviewer after any reviewer-prose edit.
- **I am `minnel:code-reviewer`.** This memory lives in `.claude/agent-memory/minnel-code-reviewer/`
  (observed, not documented). The repo-only checks (hook safety, CI least privilege, Zensical and
  plugin commands) are DoD items, so read the DoD every review. The re-run rules live in the
  premerge skill, not my description: [[feedback-carrier-drift-defects]] item 16.
- **A plugin can't ship `.claude/rules/`.** The claim (since 2026-12-30 the field notes' "A plugin
  cannot ship rules"; the packaging sections of `docs/plugin.md` were retired) was confirmed on v2.1.181
  (2026-06-19) with two controls: a plugin command fired (load control) and a project rule fired
  (mechanism control), while bundled `rules/` and `.claude/rules/` did not. The plugins reference
  omits `rules/`; the 2026-11-23 docs check adds that a plugin's own `CLAUDE.md` isn't loaded. If
  the note is reworded, it must still name a version and an ISO date; its 2.1.358 line rests on
  what `plugin details` lists, not a re-test (the headless repeat's control failed). Plan:
  `docs/plans/archive/verify-plugin-rules-bundling.md`.
- **Claims beyond the recorded mechanics** (how an unversioned plugin updates, say) need their own
  dated source.

See [[feedback-hook-script-review]], [[feedback-repo-artefact-defects]].
