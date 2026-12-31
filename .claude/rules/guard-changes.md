---
paths:
  - "plugin/scripts/*guard*.sh"
  - "plugin/scripts/command-segments.awk"
---

# Changing a guard

A change to what a guard blocks also changes the prose that describes it. Update every place
that does, in the same commit.

For the bash and git guards, and `command-segments.awk`, which both read commands through:

- in `docs/appendices/hooks.md`: Appendix C's intro, the guard's copy and caption (the drift check
  compares the copy), and the Appendix Q paragraph on `--no-verify`
- hooks (§6), sessions and git hygiene (§9) and the trust boundary (§11) in
  `docs/methodology.md`, and Appendix O's "Guards wired" item (`docs/appendices/skeletons.md`)
- `docs/plugin.md`'s "The guards" section and the guard table under its "Settings",
  `plugin/README.md` and the README's guards entry
- the scaffold's guard question (`plugin/skills/scaffold/SKILL.md`), and the descriptions in
  `plugin/hooks/hooks.json`, `plugin/.claude-plugin/plugin.json` and
  `.claude-plugin/marketplace.json`

For the test-directory guard: Appendix B's `test-writer` definition and its row in the roster
table at the top of that file (`docs/appendices/subagents.md`), the sentence naming `test-writer`
in the subagent roster (§4), the subagent-hook paragraph in hooks (§6), the test-directory guard
paragraph under "The guards" in `docs/plugin.md` (which lists the directories and the file
names), `plugin/README.md`'s guards bullet and the description in `plugin/hooks/hooks.json`.

Then grep for the guard's stance as well as its name, since the prose often paraphrases it
("destructive commands", "blanket staging", "test directories").

When a guard is added, renamed or removed, also update the paragraph under "How much use
each piece has had" in `docs/plugin.md`, which says what has run on this repository: it
names each guard and how long it has run here. A change to what a guard blocks leaves that
paragraph alone.

Before widening a git match, try real git in a scratch repo:
`git <sub> <opt> --definitely-bogus` reports the bogus flag only when git accepted `<opt>`.
An abbreviation one subcommand takes for one option can mean another option elsewhere (the
`--no-v` forms read as `--no-verbose` on add, fetch and status). Pin each false positive you
reject with a pass case in `plugin/scripts/tests/guards.sh`.
