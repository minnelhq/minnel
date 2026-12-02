---
name: feedback-update-check-review
description: Probes for update-check.sh, the SessionStart notice of a newer release (background git ls-remote, cache in CLAUDE_PLUGIN_DATA, desktop additionalContext)
metadata:
  type: feedback
---

First reviewed 2026-12-02 (feat/release-0.14.0, 0789833). Shape then: reads the loaded copy's
`plugin.json` (`version`, `repository`), a cache `$CLAUDE_PLUGIN_DATA/latest-release` refreshed
by a detached `( git ls-remote … ) </dev/null >/dev/null 2>&1 &` when `find -mtime -1` says
it's stale; `touch` before the lookup stops retries for a day. `CLAUDE_CODE_ENTRYPOINT=claude-desktop`
adds `additionalContext` (the desktop app doesn't show `systemMessage`).

- **Mutations that failed a case:** no touch, foreground lookup, no stdio redirect on the
  background job (holds stdout, hook waits), lexical sort, always/never refresh, always-desktop,
  string compare for "newer", lookup despite `MINNEL_LATEST_VERSION`.
- **Survived:** the cache-content regex (`sed -n 1p` instead), `GIT_TERMINAL_PROMPT=0` removal
  (untestable with the stub). "a fresh cache: no lookup" counts the stub's log with no wait, so
  alone it can't see a background lookup; other cases caught that mutation.
- **Test interference:** a mutation that starts extra background lookups makes later cases fail
  by race (a late write of 0.14.0 into a cache the next case reset). Read a cluster of update-check
  FAILs as one cause.
- **Sources differ:** the notice reads `plugin.json`'s `repository`; the doctor reads the
  marketplace's source. A fork marketplace gets upstream's notice.
- **Docs facts (hooks/plugins reference, 2026-12-02):** `CLAUDE_PLUGIN_DATA` is exported to hook
  commands and survives updates; `network.hosts` "doesn't allow or block any host" (declaration
  only); command hooks run in their own session with no controlling terminal.
- **Version claims:** the desktop app bundles its own Claude Code, listed as a folder name under
  `~/Library/Application Support/Claude/claude-code/` (2.1.331 for app 7.37095.0, 2026-12-02);
  `claude --version` gives the CLI's. A desktop observation stamped with the CLI's version is wrong.
- **hooks.json wiring cases** (guards.sh `wired`, 7df2981, 2026-12-02): they list entries per
  event, so wiring a script into a *second event* (check-hook under PreToolUse, update-check
  under PreCompact) survived; within-event duplicates, matcher and timeout mutants were caught.
  Probe across events: `.hooks | to_entries[] | .key as $e | .value[] | select(...)`.
- The developer's session is the desktop app, so a hand run prints `additionalContext` unless
  `CLAUDE_CODE_ENTRYPOINT` is unset; guards.sh unsets it.

**Why:** the hook is network-touching, backgrounded and clock-dependent; its defects show only
under execution and timing.
**How to apply:** any diff touching `update-check.sh` or its guards.sh block. Mutate from a
`git archive` copy with a script (see [[feedback-review-from-archive]]); suite run ~20 s.
