---
name: doctor
description: Check how Minnel is installed and wired for this project — plugin version at each scope and in the copy that runs, stale install entries, a code-reviewer agent beside the plugin's, the Definition of Done and working agreement, agent memory and jq. Use it after installing or updating Minnel, when asked which version of Minnel runs, or when a ritual, guard or the reviewer behaves unexpectedly.
allowed-tools: Bash(${CLAUDE_PLUGIN_ROOT}/scripts/doctor.sh *)
---

Check how Minnel is installed and wired for this project. This only reports: change
nothing.

1. Run `${CLAUDE_PLUGIN_ROOT}/scripts/doctor.sh "${CLAUDE_PROJECT_DIR}"` and show its output as it prints it.
2. For each WARN, give the fix it names, and say which fixes need me: an update, an edit
   outside the project, an install. Don't apply any of them.
3. For each SKIP, say why the check couldn't run and what would let it.
4. End with one line: every check OK, or how many WARNs there are.
