---
name: feedback-index-measure-review
description: Reviewing config-audit.sh's auto-memory index measure (loads) — probing Claude Code headless, the marked-lexer model that predicts it, shapes that differed, mutants authors left out
metadata:
  type: feedback
---

Split from [[feedback-config-audit-review]] on 2026-12-22. Covers `loads` in
`plugin/scripts/config-audit.sh`, reviewed twice that day (92fae7f, then the rewrite 0ddc9a6).

- **Probe Claude Code, don't reason.** `claude -p --model haiku --strict-mcp-config --tools ""
  --no-session-persistence --settings '{"autoMemoryDirectory": "<dir>"}'` in a scratch repo
  (`git init` is enough), about $0.003 a run, six in parallel. Make each index well over 200
  lines: the warning then states the count Claude Code measured. Ask "Does your context include
  a MEMORY.md? Is there a warning about its size? Quote it exactly": "quote any WARNING, else
  NONE" got a false NONE from Haiku on three of 17. Re-run any unclear answer.
- **The model that predicts it (2.1.354).** It behaves as the `marked` lexer plus a trim,
  counting UTF-16 units: only a top-level HTML token that starts with `<!--` loses its closed
  comments. Predictions from marked's block rules were right on all 22 probes of the second
  run, so derive new shapes from those rules before probing: a comment's token is its line plus
  the newlines after; `<!-->` and `<!--->` are whole comments; an indented `<!--` doesn't
  interrupt a paragraph; a list item ends at a comment indented less than its text (capped at
  three); a fence closes only on a bare run at least as long as its opener; a backtick opener
  holds no later backtick; a heading needs a space after its `#`.
- **Shapes where the script still differed on 0ddc9a6**, all at column 0 and outside the
  "indented fence or list" the docs named: a `<!-->` line with any later `-->` (the script
  dropped everything between: 105 lines against 212, so no flag); a comment line inside a
  `<details>` block; a one-space comment after a list item's unindented continuation line;
  `#tag` text; a `***` rule; a four-backtick fence holding a three-backtick line; a
  ` ```code``` ` line that opens no fence; a ` ```js ` line that closes none; indented text
  after a blank line under a list. With CRLF, Claude Code still drops frontmatter and comments
  and counts each `\r` as a character; the script drops neither.
- **Mutants authors left out, both runs.** The first: `i = j + 1` to `i = j`, `fence = !fence`
  to `fence = 1`, `'\200-\277'` to `'\200-\377'`. The second, 16 of my 20 survived: each
  alternative of a marker class (`[-*+]` to `-`, `[.)]` to `[.]`, `[0-9]+` to `[0-9]`), a
  general expression that equals a constant on every fixture (`index(s, " ")` to `3`), each
  `[ \t]` narrowed to a space, the text kept between two comments on a line, the `while` over
  further comments to `if`, and a loop bound that only stops a hang (`i < NR &&`: no fixture
  ended in a dropped comment). A "whole" fixture far under the limit pins a count from one
  side only.
- **Ubuntu 24.04's mawk (1.3.4 20240123), found 2026-12-26, fixed on fix/audit-index-old-mawk
  (reviewed 2026-12-27).** It matches the same optional item twice at the end of a regular
  expression one short (`/^ ? ?/`, `/^a?a?/`, `/^-?-?/`; `/^a?b?/`, `/^a?a?b/` and `/ ? ?$/` are
  right), so ten "whole" cases failed. `loads` now counts the indent with `substr`. To check a
  later change, extract the awk program of `loads`, generate a few thousand random indexes
  (comments at each indent, list markers, fences) and `cmp` the output under that mawk against
  gawk: 4,000 gave no difference. A mutant the author left out survived: `== " "` to `!= "<"`
  in the indent loop, since every fixture with a comment inside a line had it after
  `- a line `. The `comcol` fixture (955406e) now catches it, and only it: when a case is added
  for a survivor, apply the mutant by hand and read which case fails.

**Why:** the author's probes and fixtures each put a shape in one setting (after `- ` rows, one
digit, spaces not tabs), which hid the dependence on the setting.
**How to apply:** any diff to `loads` or its `guards.sh` cases. Vary the list marker, the
indent, the line ending and what follows the shape. Check a docs sentence that lists where the
script differs against the probes, and its count of indexes tried.
