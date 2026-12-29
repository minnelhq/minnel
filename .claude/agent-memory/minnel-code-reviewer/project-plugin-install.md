---
name: project-plugin-install
description: Verified install and update mechanics of the Minnel plugin, and the facts behind the plugin doc's "loosening user-only skills" text
metadata:
  type: project
---

Split from [[project-plugin-minnel]] on 2026-12-02.

**Why:** the plugin doc and README make claims about installing, updating and invoking the
plugin's skills; these are the checked facts to hold them against.

**How to apply:**
- **Install and update facts (verified 2026-11-23 on v2.1.330).**
  - `version` in `plugin.json` wins over the commit SHA, so installs keep their cached copy until it
    changes. Raise it only in the release commit (DoD Release item).
  - `claude plugin update minnel@minnel` refreshes the marketplace itself and moves the install
    (observed in an isolated `CLAUDE_CONFIG_DIR`). The shell `claude plugin marketplace update`
    only refreshes the catalogue; the in-session `/plugin` Marketplaces tab's update does move
    installs. Prose saying "the marketplace update moves nothing" must name the shell command.
  - The update moves only the most specific scope installed for the current project (from
    2.1.281); each worktree path has its own project-scope entry. The new version loads next
    session or after `/reload-plugins`. Sourced 2026-12-02 from the CLI reference's "Which scope
    the command updates" (`plugins/cli-reference.md`): it checks local, project, user, then
    managed. Observed the same day on 2.1.334: a bare update in this repo moved the project-scope
    install and left user scope behind. Prose naming only "project-scope install, that one"
    misses a local-scope install (fix/retro-0.15.0 review).
  - Within a scope, project or local, the update moves the repository's first listed entry whose
    folder exists, from any checkout, so a worktree's entry can block the main checkout's (2.1.358,
    2026-12-29). Uninstall with `--keep-data`, then install, in the blocked folder moves only that
    one. The reinstalled entry goes to the end of the list, so the block returns at the next
    release. A local-scope install in a worktree writes the main checkout's
    `.claude/settings.local.json` (probed the same day).
  - Auto-update is off by default for a third-party marketplace.
  - Worktree entries: `docs/plugin.md`'s worktree paragraph records the CLI and desktop-app tests
    (2.1.332, 2026-12-02). Hold doctor's worktree lines against it.
  - Minimums (Claude Code CHANGELOG): in-session `/plugin install <p> --marketplace <src>` 2.1.275;
    shell `claude plugin install --marketplace` 2.1.292.
  - Unverified gap: a *fresh* install clones `main` at HEAD, so it can get unreleased plugin
    commits under the old version label.
- **Loosening user-only skills (plugin doc "Install this plugin").** Which skills are
  Claude-run: [[feedback-plugin-review]]. Facts to
  check any prose against (skills docs fetched 2026-11-25): `${CLAUDE_PLUGIN_ROOT}` is substituted
  *only in plugin skills*, so a project copy of `retro` (which runs
  `${CLAUDE_PLUGIN_ROOT}/scripts/config-audit.sh`) breaks; `scaffold` uses `${CLAUDE_SKILL_DIR}`
  and survives a folder copy. A project skill named `plan` replaces the built-in `/plan` in a
  local terminal session. `Skill(<name>)` deny rules in `permissions` restrict which skills
  Claude invokes, with no plugin exclusion in the docs (untested on plugin skills); see
  [[feedback-prose-pass-defects]] item 31 for the one-way-door check. A `/name` after plain
  text must be a separate word with no punctuation attached, or the call is blocked (sourced: the
  "Control who invokes a skill" section, below the deploy example: "If Claude tries when your
  message doesn't include `/deploy` as a separate word with no punctuation attached, Claude Code
  blocks the call"; the "Where you write the skill's name" table states only the condition).
