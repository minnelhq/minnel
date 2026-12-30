---
paths:
  - "**/*.md"
  - ".claude/**"
  - "plugin/**"
---

# Name before you number

A reader can land mid-page without the file a number points into. Name a section, appendix,
consistency check or plan stage first, by its heading or the thing it holds, and give the number
or letter after it as a pointer: "the retro (§8)", "the retro skill (Appendix L)", "the hook's
drift check". Never use a bare `§N`, check letter or stage number as a noun ("as §11 says",
"Check E", "reviewer-usability Stage 2"). For a plan stage, say what it found, not which stage it
was.

- A parenthesised `(§N)` or `(see §N)` after the words it explains is a pointer, and stays.
- A plan may cite its own stages by number, as Appendix D's Deviations do.
- The plugin's skills, agents, hooks and scripts cite no `§N`: adopters read them without
  `methodology.md`.
- Released changelog entries and archived plans stay as written. An ADR body changes only with a
  dated amendment in its status line.
- Headings, and a table that lists the sections, are exempt.
- When a section is retitled, its name changes wherever it is cited, as its number would.
- A range of letters or numbers takes in everything between its ends. Write "Appendices J to N, P
  and R" when O and Q are something else, not "Appendices J to R".
- The consistency hook's bare-number check flags a `§N` outside parentheses in the docs (the
  backlog and a live plan included), `README.md`, `CONTRIBUTING.md`, the templates and the
  changelog's Unreleased section. Write a quoted example as a code span.
