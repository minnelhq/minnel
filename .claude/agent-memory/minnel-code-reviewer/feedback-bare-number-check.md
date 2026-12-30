---
name: feedback-bare-number-check
description: docs-consistency.sh's bare-number check (a §N outside parentheses): its shape, how GitHub and the site render the list shapes it guesses at, probed misses, mutants checked, and how to probe it
metadata:
  type: feedback
---

Split from [[feedback-consistency-hook-checks]] on 2026-12-30, when that note passed 5 KB. The
rule the check enforces is `.claude/rules/name-before-number.md`.

**Shape (2026-12-30, `check_bare_number`, after fix/bare-number-wraps).** One awk pass in the C
locale that counts parentheses byte by byte through a paragraph or list item, and skips code
spans by toggling on each backtick, so a span may wrap. A blank line, a line of only `>`, a
table row, a backtick fence or a heading (`#` marks, then whitespace or the line's end, so
`#136` is prose) ends the paragraph. A bullet starts an item anywhere. A numbered line starts
one at the start of a block, or after an item when its indent is no deeper than the last marker
(`at`, from `indent()`) or its number is 1. Reads only the Unreleased section of `CHANGELOG.md`;
skips `docs/design/` and archived plans; runs on a live plan, the root README and CONTRIBUTING,
and `templates/` (prose that lists its scope tends to leave those three out).

**What the renderers do (2026-12-30: markdown-it-py 4.4.0 as CommonMark, and the site's
Python-Markdown 3.11.4).** Check a "false positive" against GitHub's reading before reporting it.

- After an item, a numbered line indented less than the item's text starts a list on GitHub,
  whatever its number. So an unindented "2026. See" after an item is an item, not a false
  positive. Indented to the item's text, only `1.` starts one. The hook compares with the
  marker's indent, not the text's, so `1. a` then ` 2. b` reads as prose: a miss only when a
  parenthesis is open.
- `1.` interrupts a plain paragraph on GitHub; the hook reads it as prose (a miss).
- The site differs: Python-Markdown turns a wrapped "  2026. See" inside an item into a new item
  and a line starting `#136` into a heading. The hook follows GitHub, so neither is flagged, and
  no check sees the broken render. Bullets in mid-paragraph are the reverse case, by design.

**Other probed shapes (2026-12-30, the same under awk 20200816, gawk 5.4.2, mawk 20260302 and
Ubuntu 24.04's mawk 20240123).**

- False positives: `~~~` fences, indented code, HTML comments, front matter, footnotes and link
  text (`[§2](…)`) are read as prose. A four-backtick fence around a three-backtick one flips
  the fence toggle. A double-backtick span holding a backtick leaves the span count odd.
- Misses: a blockquoted item (`> - …`) starts no item, `---` ends no paragraph, a lone `1.`
  with no text starts none, an indented heading is read as prose. Anything inside parentheses
  passes ("(as §8 says)").
- Mutants. The six alive after the 183-case suite have cases in the 189-case one: the `1.`
  exception unanchored (`/1\.[[:space:]]/`, so "2021." or "11." counts), `indent()` counting
  spaces only, `/^#+$/` as `/^#$/`, the heading rule's whitespace as a space, `<= at + 1`, and
  the `1.` exception moved outside `item &&`. The last two pin the hook's reading where it
  departs from GitHub's, which the function comment now states. Equivalent: the `1.` exception
  without its trailing space, `/^#+[[:space:]]*$/`, `indent()` off by one on both sides,
  loosening the Unreleased match.

**How to apply:** probe through the hook, not the awk alone: a throwaway repository whose
`docs/methodology.md` has `## N.` headings, the edit's JSON on stdin and `CLAUDE_PROJECT_DIR`
set. The suite needs its tree to be a git checkout (`git clone` into scratch, not `git archive`)
and takes about 20 seconds; run mutants in parallel with `MINNEL_HOOK=<mutant>` through a small
runner script (BSD `xargs -I` caps the command at 255 bytes). Two cheap wide checks: print
`depth:code:item` for each line under the old and new awk programs over every tracked `*.md`
and diff (no line differed on 2026-12-30), and `cksum` the findings on a few thousand random
documents under each awk. Ubuntu 24.04's mawk needs no CI: `podman machine start`, then the
cached `ubuntu:24.04` image (mawk is in the base image; git and jq need apt). Stop the machine
afterwards and leave the image. `--changed <root commit>` sweeps every tracked file.
