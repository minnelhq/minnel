---
paths:
  - "*.md"
---

# House voice

How prose in this repo should read.

Applies to the narrative docs: `README.md` and `CONTRIBUTING.md` at the root, `plugin/README.md`,
and `index.md`, `methodology.md`, `field-notes.md`, `worked-example.md` and `plugin.md` under
`docs/`. It also covers `CHANGELOG.md` entries and plan and backlog notes. Apply it as you write,
not in a later pass.
Reference artefacts under `docs/appendices/` are exempt where their structure or punctuation is
deliberate (skeletons, tables, skill definitions).

British English and the §N/appendix consistency rule already bind (see `CLAUDE.md` and the
Definition of Done). This guide covers voice, not those.

## Principles

**Lead with the point.** Put the claim or the change first. Cut throat-clearing openers.
- Before: "It's worth noting that the context window is a scarce resource."
- After: "The context window is scarce."

**Prefer short sentences.** Break a long, qualified sentence into two. A reader should not have
to hold three clauses at once.
- Before: "The plan, which lives in a file so it survives compaction, is loaded by stage rather
  than whole, because reloading it in full taxes the context window on every turn."
- After: "The plan lives in a file so it survives compaction. Load it by stage, not whole: a full
  reload taxes the context window every turn."

**Vary the rhythm.** A run of same-length sentences reads as generated. Set a short sentence
against a longer one. Read it aloud; if the cadence is flat, recast.

**Use em-dashes sparingly.** Reach for a comma, a full stop, or parentheses first. One em-dash in
a paragraph is plenty; three is a tell.
- Before: "Hooks run at the moment of the edit — deterministic, fast — and they catch what review misses."
- After: "Hooks run at the moment of the edit: deterministic and fast. They catch what review misses."

**Drop formulaic constructions.** These read as machine cadence; rewrite to a plain declarative:
- "not just X, but Y"
- "it's not X, it's Y"
- the reflexive rule-of-three triad ("fast, cheap, and reliable") where two terms would do
- "Note that", "It's important to", "Simply"

**Cut hedging.** Delete "quite", "fairly", "arguably", "in many cases" unless the qualification
carries real weight. State the claim, or drop it.

**No emoji. No decorative bold.** Bold a term on first definition at most.

**Name before you number.** `.claude/rules/name-before-number.md` says how to cite a section,
appendix, consistency check or plan stage.

## Self-test

Before committing prose, scan for: an em-dash a comma would replace, a "not X but Y", a default
triad, an opening hedge, three same-length sentences in a row, and a spliced line far longer or
shorter than its neighbours (reflow the paragraph). After inserting or rewording a sentence, read
the one that follows it: if it opens with "It", "This" or "They", name the noun. Name it too where
a phrase points at something the page doesn't show ("older versions": of what?), and cut a pointer
from a page to itself. Fix what you find.
In the hard-wrapped files, the consistency hook's line-length check flags a line over 100 columns.
