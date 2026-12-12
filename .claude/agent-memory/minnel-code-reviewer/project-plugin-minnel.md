---
name: project-plugin-minnel
description: The shipped plugin (Minnel, in plugin/), Check E pinning it to the appendices, what "ran here" means, the reviewer's own identity, and the plugin-cannot-ship-rules claim
metadata:
  type: project
---

The methodology ships as a plugin named **Minnel** in `plugin/`, listed by the root
`.claude-plugin/marketplace.json` (install `minnel@minnel`). The plugin files are the source; the
appendices keep embedded copies, and Check E in `.claude/hooks/docs-consistency.sh` flags drift
between each pair (A, B, both C guards, D–H, J–N, P, Q, and `templates/CLAUDE.template.md` vs the
scaffold's copy). ADR 0004 records the decisions. Install and update mechanics are in
[[project-plugin-install]]; reviewing a release cut in [[project-release-cut-review]].

**Why:** document and plugin ship under one version and one CHANGELOG, so drift between an
appendix and its plugin file is a defect class like a dangling §N.

**How to apply:**
- **Namespacing.** Plugin skills run as `/minnel:<name>`, agents as `minnel:<agent>`. Grep tracked
  prose for bare `/scaffold`, `/plan` etc. meant as the *plugin* skill.
- **Check E blind spots.** Appendix H's example version headings and the prose around the D and G
  skeletons are not compared (hook header limitations), so check those by hand.
  `disable-model-invocation: true` is compared within each J–N pair and by an every-skill check
  that skips the skills named in `CLAUDE_RUN_SKILLS` (`accept` and `doctor` since the 0.13.0 branch); if the
  key returns to `drop_skill_keys`, an appendix losing it would pass again. How to mutation-test:
  see [[feedback-plugin-review]].
- **Scripts with no appendix copy.** Check E's PAIRS pairs only the three Appendix C scripts.
  `tests-dir-guard.sh`, `config-audit.sh`, `plan-recovery.sh` and `check-hook.sh` (0.14.0 branch)
  have no embedded copy; Appendices B, L and C (C for both hooks) say how to wire them without it. `doctor.sh` is plugin-only, in
  `docs/plugin.md` with no letter, as `/minnel:scaffold` is (0.13.0 Decisions); so is
  `update-check.sh` (0.14.0 Decisions), though the DoD's "new hook script gets an appendix
  paragraph" has no exception for it (flagged 2026-12-02). A new plugin script: ask where a
  non-plugin adopter gets it, and whether the DoD's wiring rule is met. The count of these in
  `docs/plugin.md` ("Three helper scripts…") and the docs-consistency.sh header lagged
  check-hook.sh on the 0.14.0 branch: recount on any new script.
- **Counts of pairs.** Prefer prose with no PAIRS count; when prose states one, count the heredoc
  rows yourself (ADR 0004's first draft miscounted).
- **"Has run here" claims** (plugin doc "Install this plugin", ADR 0004, and the repo-setup text in
  `CONTRIBUTING.md` since 2026-11-25) must match what `.claude/settings.json` wires (`minnel@minnel`
  from GitHub since 2026-11-23), not what the plugin ships. The less-use list lives in the plugin
  doc and ADR 0004; a change to one strands the other.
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
  plugin commands) are DoD items, so read the DoD every review. My re-run rule lives in my own
  description since the 0.13.0 branch; the others point to it.
- **A plugin can't ship `.claude/rules/`.** The plugin doc's claim was confirmed on v2.1.181
  (2026-06-19) with two controls: a plugin command fired (load control) and a project rule fired
  (mechanism control), while bundled `rules/` and `.claude/rules/` did not. The plugins reference
  omits `rules/`; the 2026-11-23 docs check adds that a plugin's own `CLAUDE.md` isn't loaded. If
  the bullet is reworded, it must still name both controls, a version and an ISO date. Plan:
  `docs/plans/archive/verify-plugin-rules-bundling.md`.
- **Claims beyond the recorded mechanics** (how an unversioned plugin updates, say) need their own
  dated source.

See [[feedback-hook-script-review]], [[feedback-repo-artefact-defects]].
