---
name: feedback-config-audit-review
description: Probes for config-audit.sh, the retro's read-only audit — path-check mutants, the 5 KB note-size check and the auto-memory folder argument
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
- **`in_repo`'s readers (ba1558c, 2026-12-26)** read the whole file list, so `printf` never
  writes to a closed pipe: see [[feedback-closed-pipe-review]] for the mutants and which awk
  catches them. Its folder branch had no case before the long-list fixture.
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
- **Index measure, `loads`.** See [[feedback-index-measure-review]].

**Why:** the audit is a heuristic over arbitrary paths, and its defects showed only under
mutation or an odd root, never by reading.
**How to apply:** any diff touching `plugin/scripts/config-audit.sh` or its guards.sh fixture.
For a `case` pattern with alternatives, or a check meant for both project and user scope, mutate
each alternative and each scope, not just the one the author tested. Run `mutate.sh` from a
`git archive` copy; three mutants took about 90 s on 2026-12-12.
