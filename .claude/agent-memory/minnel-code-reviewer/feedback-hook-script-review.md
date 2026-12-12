---
name: feedback-hook-script-review
description: What to check when reviewing the repo's bash hooks: shebang and shell portability, BSD grep word boundaries, testing grep and traps
metadata:
  type: feedback
---

When reviewing shell hooks in `.claude/hooks/`, check these specifically (the first one, `docs-consistency.sh`, shipped 2026-06-20 — see [[project-repo-shape]]): Gating and roots are in [[feedback-hook-gating-review]]; the consistency hook's per-check shapes in [[feedback-consistency-hook-checks]] (split 2026-12-12).

- **Shebang vs invocation shell.** Hooks are invoked by their executable path from `.claude/settings.json` (`$CLAUDE_PROJECT_DIR/...`), so they run under their shebang — but if the exec bit is ever lost, Claude Code may fall back to `sh`. A bash-only construct (e.g. process substitution `done < <(...)`) is a **parse-time** syntax error under `sh`, so a runtime re-exec guard cannot rescue it → exit 2 on every edit. `docs-consistency.sh` keeps `#!/usr/bin/env bash` but its body is deliberately POSIX sh-clean (heredoc-fed `while`, not process substitution), so it parses and runs identically under both shells. **Verify any new hook with `sh -n hook.sh`.** This is the single most likely way a hook breaks editing.
- **`\b...\b` word boundaries are safe against substring over-match** on BSD/macOS grep (`grayscale` does not match `\bgray\b`, `catalogue` not `\bcatalog\b`, `epicenter` not `\bcenter\b`). Verified on macOS BSD grep. The US-spelling wordlist is curated exact-word data and lives only in `.claude/` (out of scope) so it never self-flags.
- **But `\b` next to punctuation is NOT portable.** macOS BSD grep (2.6.0-FreeBSD) treats end-of-line after a non-word char as a word boundary (`echo 'a .' | /usr/bin/grep -E '\.\b'` matches); GNU grep and Python `re` do not. So a pattern like `(\.|-A)\b` behaves differently per platform. Seen 2026-11-22 reviewing the Appendix C git-guard: the old `(-A|\.|--all)\b` blocked `git add .` on macOS but passed it on GNU. Prefer explicit `[[:space:]]`/`$` delimiters around punctuation-bearing tokens.
- **Testing grep here:** in the Bash tool, `grep` is a shell function wrapping ugrep, not the binary a hook runs. Test with `/usr/bin/grep` (BSD). No GNU grep is installed and the container daemons were off (2026-11-22); Python `re` (`\s`, `\b`) is an adequate stand-in for GNU ERE semantics on these patterns.
- **Probing an INT trap.** A background job from a non-interactive shell starts with SIGINT ignored, and `kill -INT $pid` on a shell waiting for a child that exits normally just carries on (bash and dash both), so either probe falsely shows "trap not run". Mimic Ctrl-C instead: start the script in its own process group with SIGINT reset (`perl -e 'use POSIX; setpgid(0,0); $SIG{INT}=q(DEFAULT); exec @ARGV' sh script &`) and `kill -INT -- -$pid`. Used 2026-11-24 to confirm all-awks.sh's INT/TERM traps clean its temp dir under dash and sh (rc 130/143).

**How to apply:** probe these cases with synthetic payloads, as [[feedback-consistency-hook-checks]] says, rather than reasoning about them.
