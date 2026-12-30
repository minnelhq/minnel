---
name: feedback-scaffold-review
description: How to review a change to the scaffold skill or its templates — the optional-file matrix, a new drift pair's two lines, placeholders GitHub drops
metadata:
  type: feedback
---

Reviewing `plugin/skills/scaffold/SKILL.md` and its templates. First seen 2026-12-23
(feat/architecture-document-skeleton, the optional `docs/architecture.md`); recheck against the
skill's current text.

- **Walk an optional file through the whole matrix.** For a file the scaffold writes only on
  request, tabulate: the file exists or not; `CLAUDE.md` exists (skipped) or is being written;
  the answer is yes, no, or the question was skipped; the file is named in `$ARGUMENTS`. Each
  cell needs a stated outcome. The cells that slipped: yes with an existing `CLAUDE.md` (the
  document is written and nothing points to it, and `/plan` reads only what `CLAUDE.md` points
  to); a question skipped "when the file exists" with no "unless I named it", so a named file
  is never overwritten (the `commit-msg` step has the clause).
- **Ask for the symmetric instruction.** The skill said what to report on a decline with an
  existing `CLAUDE.md` (name the pointers to remove) and nothing for an accept (the pointers to
  add). The likeliest route to the gap is a re-run: decline first, say yes later.
- **Step 2 must look for what a question proposes to write.** A document kept elsewhere
  (`ARCHITECTURE.md` at the root) otherwise gets an empty twin, and `CLAUDE.md` points at the
  twin. Check whether the answer can name another path and whether the pointers follow it.
  Once the skill handles a document elsewhere, the matrix gains a third state per file (absent,
  at the default path, elsewhere) and the leftover cells are: both exist; the proposal to point
  at the other file is declined; the template's opening comment still names the default path
  (2026-12-23 re-run: a live run fixed the comment unprompted, the skill doesn't say to).
- **A sentence the scaffold strips from a template** may be the only cue for a later step
  ("add them back with the file"). Read what the written file still says once it's gone: the
  template's opening comment kept "(linked below)" with nothing linked below.
- **A new drift pair needs two lines in the consistency hook**: its PAIRS row and its path in
  the `case` that gates the drift check. Mutants: drop the gate entry (the template side then
  exits 0 on drift, the plugin side still 2); drop the row (both exit 0). Then check the
  carriers: `CLAUDE.md` Layout, the table in `docs/appendices/README.md` and the sentence above it, ADR 0004's
  source-of-truth bullet (it names the pairs), the changelog line.
- **A changelog line for a scaffold feature can miss the template edit that came with it.**
  `CLAUDE.md`'s Conventions count template changes as user-facing: `git diff --stat` the
  `templates/` files and find each in `[Unreleased]`.
- **Placeholders that parse as HTML tags vanish on GitHub.** `# <Project name>` renders as an
  empty `<h1>` (seen 2026-12-23 with
  `gh api repos/<owner>/<repo>/contents/<path> -H "Accept: application/vnd.github.html"`).
  A placeholder is a tag when its first word is letters, digits or hyphens and every later
  word is a valid attribute name (letters, digits, `_ . : -`); a comma, semicolon or
  apostrophe makes it text. Matters most where a doc links to the template's GitHub page.
  A file not yet on the remote can't be rendered this way: say the render is inferred.

**Why:** the skill is a procedure a model follows, so a cell with no stated outcome is filled
by guesswork, and the scaffold's output is the adopter's first contact with the methodology.
**How to apply:** any diff touching the scaffold skill, its templates or `templates/`. Read the
steps as a program ([[feedback-plan-ritual-defects]] item 25); drift-check probes are in
[[feedback-plugin-review]], template twins in [[feedback-repo-artefact-defects]] item 24.
