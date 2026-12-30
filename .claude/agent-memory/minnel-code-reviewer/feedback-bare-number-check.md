---
name: feedback-bare-number-check
description: docs-consistency.sh's bare-number check (a §N outside parentheses): its shape, probed false positives and misses, surviving mutants, and how to probe it
metadata:
  type: feedback
---

Split from [[feedback-consistency-hook-checks]] on 2026-12-30, when that note passed 5 KB. The
rule the check enforces is `.claude/rules/name-before-number.md`.

**Shape (2026-12-30, `check_bare_number`).** One awk pass in the C locale that counts
parentheses byte by byte through a paragraph or list item, and skips code spans by toggling on
each backtick, so a span may wrap. Skips headings, table rows and backtick fences, and each ends
the paragraph, as does a blank line or a line of only `>`. Reads only the Unreleased section of
`CHANGELOG.md`; skips `docs/design/` and archived plans; runs on a live plan, the root README
and CONTRIBUTING, and `templates/` (prose that lists its scope tends to leave those three out).

**Probed 2026-12-30, the same under awk 20200816, gawk and mawk.** Recheck each against the
current hook before citing it.

- Fixed after this probe, on the branch `fix/bare-number-wraps`: after an item, a numbered line
  starts an item only when it is indented no deeper than the last marker or its number is 1, and
  a heading needs a space or the line's end after its `#` marks, so `#136` is prose.
- False positives. After an item, a wrapped line with no indent that starts "2026. See", or an
  indented one that starts "1. ", still resets the counts. `~~~` fences, indented code, HTML
  comments, front matter, footnotes and link text (`[§2](…)`) are read as prose. A four-backtick
  fence around a three-backtick one flips the fence toggle. A double-backtick span holding a
  backtick leaves the span count odd, so a later code-span example reads as bare.
- Misses. A blockquoted list item (`> - …`) starts no item, `---` ends no paragraph, and `1.`
  in the middle of a paragraph starts no item. Anything inside parentheses passes ("(as §8
  says)").
- By design: `-`, `*` or `+` with a space starts an item in the middle of a paragraph. GitHub
  renders it as one; Python-Markdown, which builds the site, does not. Don't report it.
- Mutants. The three that survived the first suite (the heading rule narrowed to `## `, the
  bullet and number rules without their trailing space) have cases now. Equivalent: the `1.`
  exception without its trailing space (the number rule before it asks for one), loosening the
  Unreleased match, and swapping the blank-line and Unreleased rules.

**How to apply:** probe through the hook, not the awk alone: a throwaway repository whose
`docs/methodology.md` has `## N.` headings, the edit's JSON on stdin and `CLAUDE_PROJECT_DIR`
set. `--changed <root commit>` sweeps every tracked file for findings an existing doc would
give on its next edit. The suite takes about 20 seconds and runs in parallel under `xargs -P`
with `MINNEL_HOOK=<mutant>`. In a probe repository stage paths by name: the git guard blocks
`git add -A`.
