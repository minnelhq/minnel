---
name: feedback-config-audit-review
description: Probes for config-audit.sh, the retro's read-only audit — path-check mutants, the 5 KB note-size check, the auto-memory index measure and how to probe Claude Code for it
metadata:
  type: feedback
---

Split from [[feedback-plugin-scripts-review]] on 2026-12-12, when that note passed 5 KB.

- **Path check (first reviewed 2026-11-24).** Mutate it in a `git archive` copy: each
  `list_files` location, `find -L` (symlinked rules), the anchored tail match (`docs/c.js` beside
  `docs/c.json`), the `./` strip, the git-remote skip (a blanket `@` skip hid
  `node_modules/@types/...`) and a line-start `@import` must each fail a guards.sh case. A new
  file location needs its own case. `${CLAUDE_PLUGIN_ROOT}` (and `${CLAUDE_PROJECT_DIR}`) are
  substituted in a plugin skill's body and `allowed-tools` Bash rules, not in the Bash tool's
  environment. To run it under dash, put an `sh -> /bin/dash` link first on PATH and run
  `./guards.sh`. Claude Code's `/doctor prompt-audit` overlaps it for instruction files; check the
  docs keep that positioning.
- **Size check, `big_notes` (added bc37dc5, reviewed 2026-12-12).** The author's mutant list
  covered the threshold, the filter widened and narrowed one way, the section and the rounding.
  Three mutants it left out survived: dropping the `*/agent-memory-local/*` alternative,
  narrowing the filter to the project (`"$ROOT"/*/agent-memory/*`, so `~/.claude/agent-memory/`
  goes unchecked) and `-gt` to `-ge`. The fixture had a big note only in the project's
  `agent-memory/`. The filter matched the absolute path, so a project under any folder named
  `agent-memory` had its rules flagged; and it counted `MEMORY.md`, an index whose own limit is
  Claude Code's 200 lines or 25 KB (sub-agents docs, 2026-12-12), not a note to split.
  The fix (6e139fb) anchored the filter to `$ROOT`/`$USER_DIR` and skipped `*/MEMORY.md`, with a
  case per scope for notes, but its only big `MEMORY.md` fixture was project-scope: narrowing the
  skip to `"$ROOT"/.claude/agent-memory/*/MEMORY.md` survived. Same lesson, one level down: a
  skip rule needs a fixture in each scope too.
- **Auto-memory folder argument (feat/retro-auto-memory, reviewed 2026-12-15).** The author's 16
  mutants left out three that survived: `find -L` → `find` on the folder (no fixture passes a
  symlinked folder, and BSD find doesn't descend a symlink named on its command line), `-name
  '*.md'` dropped (no non-Markdown file in the fixture), and the slash loop's `!= /` guard (no
  case passes `/`, which `find -L /` then walks whole). Ask for a fixture with a symlink, a
  non-matching file and a degenerate argument whenever a `find` gains a new root.
- **Index measure, `loads` (92fae7f, reviewed 2026-12-22).** Probe Claude Code, don't reason:
  `claude -p --model haiku --strict-mcp-config --tools "" --no-session-persistence --settings
  '{"autoMemoryDirectory": "<dir>"}'` in a scratch repo, asking it to quote any MEMORY.md
  warning, cost $0.003 a run. Make each index well over 200 lines: the warning then states the
  count Claude Code measured. On 2.1.354 it behaved as a Markdown lexer plus a trim, counting
  UTF-16 units: an emoji counts two; blank lines at the end, after frontmatter and after a
  dropped comment aren't counted; a comment indented under four spaces is dropped unless it
  sits in a list item; every comment on a line goes; `~~~` fences protect a comment; `<!-->`
  stays; a `---` first line with any later `---` drops all between. The author's probes put
  each shape after list rows, which hid the list dependence. Mutants left out that survived:
  `i = j + 1` to `i = j`, `fence = !fence` to `fence = 1`, `'\200-\277'` to `'\200-\377'`.
  A "whole" fixture far under the limit pins a count from one side only.

**Why:** the audit is a heuristic over arbitrary paths, and its defects showed only under
mutation or an odd root, never by reading.
**How to apply:** any diff touching `plugin/scripts/config-audit.sh` or its guards.sh fixture.
For a `case` pattern with alternatives, or a check meant for both project and user scope, mutate
each alternative and each scope, not just the one the author tested. Run `mutate.sh` from a
`git archive` copy; three mutants took about 90 s on 2026-12-12.
