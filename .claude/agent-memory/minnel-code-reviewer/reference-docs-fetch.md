---
name: reference-docs-fetch
description: Where to fetch Claude Code and Claude model docs as Markdown with curl to verify version-gated or model-ID claims
metadata:
  type: reference
---

Both doc sites return Markdown when the page path ends in `.md` (worked with plain `curl -sSL`, 2026-11-24):

- Claude Code commands reference: `https://code.claude.com/docs/en/commands.md`. Built-in commands appear in its table without a "**[Skill]**" tag; bundled skills carry one. `/security-review` was untagged (built-in) on 2026-11-24.
- Models overview: `https://platform.claude.com/docs/en/about-claude/models/overview.md`. Its "Claude API ID" row holds the current IDs.
- Claude Code's own CHANGELOG for version gates: `https://raw.githubusercontent.com/anthropics/claude-code/main/CHANGELOG.md`; find the `## 2.1.N` header above the entry. It outranks `--help` and the validator's hints.

- Hooks reference: `https://code.claude.com/docs/en/hooks.md`. On 2026-12-02 it said: `PreCompact`
  stdout becomes instructions for the compaction summary; `SessionStart` plain stdout becomes
  context; SessionStart matchers are `startup`, `resume`, `clear`, `compact` and `fork` (`/branch`,
  `--fork-session`); `PostCompact` has no decision control; `cwd` in the input follows `cd` and
  `EnterWorktree` while `CLAUDE_PROJECT_DIR` stays put.

- Plugin CLI reference: `https://code.claude.com/docs/en/plugins/cli-reference.md` (per-command
  flags and behaviour, e.g. `### plugin update` → "Which scope the command updates").
  `plugins-reference.md` (no slash) is the manifest/variables reference, not the CLI.

- Subagents: `https://code.claude.com/docs/en/sub-agents.md` (`### Choose a model`); model config:
  `https://code.claude.com/docs/en/model-config.md` (env-var table, `opusplan`). On 2026-12-09 they
  said: the model comes from the first of the Agent tool's per-invocation `model` (an alias only,
  not a full ID or `inherit`), the definition's `model` (including `inherit`),
  `CLAUDE_CODE_SUBAGENT_MODEL`, the main conversation's. So the env var does nothing for a `model:
  inherit` agent such as the reviewer, unless `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`. An inheriting
  subagent takes the model the session is using when it starts (model-config, `/model` switch
  paragraph); what that is under `opusplan` is inferred, not stated. The subagent roster (§4) said
  "set `CLAUDE_CODE_SUBAGENT_MODEL` for one run" until 2026-12-09, when it moved to the
  per-invocation alias; flag the env var if it comes back as a way to change the reviewer.

- `/code-review`: `https://code.claude.com/docs/en/code-review-local.md`; name clashes in
  `skills.md` ("Resolve skills that share a name", "How a skill gets its command name"). On
  2026-12-15 (2.1.347): `/code-review` is a bundled skill, `/review` its alias; its target can be a
  PR, branch, path or a git revision range; in a terminal it runs as a background subagent, in the
  desktop app it reports through `ReportFindings`; in a `-p` run it prints them in its reply; the
  docs tie none of these to the effort level, so a desktop or headless observation doesn't
  disprove the terminal claim (re-checked 2026-12-15, the medium-trial branch); on Opus 5.5 below
  `max` it hides nits and pre-existing bugs. A plugin skill also gets its bare `/name` unless another command holds it,
  and a project skill or command takes a bundled skill's name. So a skill or command named
  `review` collides with the `/code-review` alias: check any new skill name against commands.md.
  On 2026-12-30 `skills.md` said: a project skill's `name` sets its command and the folder name
  invokes it too, so renaming a copy means changing both; `${CLAUDE_SKILL_DIR}` and
  `${CLAUDE_PROJECT_DIR}` are substituted in the body and in `allowed-tools` Bash rules; a
  `.claude/commands/` file takes a skill's frontmatter except `name` and `paths`; `/plan` and
  `/security-review` carry no Skill tag.

Save fetched pages in the scratchpad and grep them there. Fetch model IDs each time: the
example IDs in the docs go stale with each model release.
