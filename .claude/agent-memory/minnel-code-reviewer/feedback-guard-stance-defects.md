---
name: feedback-guard-stance-defects
description: A guard's behaviour changes but the prose that states its stance doesn't; carriers to grep, and collective nouns narrowed without saying what they dropped
metadata:
  type: feedback
---

Item 17 of [[feedback-carrier-drift-defects]] until 2026-12-30. Probes for the guards themselves
are in [[feedback-guard-review]].

**A guard's behaviour changes but the stance prose doesn't.** Grep the stance as well as the guard's name: `git grep -nE "commits?, pushes|behind your approval|accidental commit|reviewed by"`. The bash guard's stance carriers (2026-11-25): the trust boundary's (§11) "the bash-guard against destructive commands", Appendix O's "Guards wired" item, `hooks.json`'s description, Appendix C's caption, the plugin doc, `plugin/README.md` and scaffold question 10; grep `destructive`. `.claude/rules/guard-changes.md` lists carriers for authors, the plugin doc's has-run paragraph included (checked 2026-12-12). Check a guard change against the rule's list, and the list against the change. Hooks' (§6) "physically unable … regardless of what it is asked" outclaims the plugin doc's "catches slips … a file written through `Bash` isn't covered"; a fix to the directory list there left it (fixed in 7e30e3e: §6 now says `Write` or `Edit` only, `Bash` not covered).

Narrowing "the guards" to "the bash and git guards" drops the test-directory guard without saying so (2026-12-02, a1cce77, plugin doc's starting-points list). When a collective noun is narrowed, list what it covered (`plugin/hooks/hooks.json`) and account for each member.

**Why:** the stance is restated in several files, and a guard change tends to update only the one beside the script.
**How to apply:** any diff that changes what a guard blocks, asks about or lets through.
