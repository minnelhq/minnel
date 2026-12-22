---
name: wrap
description: Close out the session — confirm durable records are current, close a finished plan, then summarise and name it.
disable-model-invocation: true
---

End-of-session wrap. Work in order; do not edit files until I confirm each write.

1. Durable records — check and update:
   - Active plan: advance the current stage, tick completed steps, note deviations.
   - Changelog: draft any user-facing changes in the format the conventions in context
     name (Keep a Changelog under [Unreleased] by default).
   - Decisions: log any made this session in the plan, or propose an ADR if significant.
   - Corrections: add anything I had to correct this session to the plan's Corrections
     section, one dated line each, without proposing a fix: /retro reads them across the
     plan's sessions. If the plan has no Corrections section, add one after its Decisions,
     as Appendix D's skeleton does. With no active plan, list them in your closing message
     instead.
   - Undelegated work: add anything this session did in the main conversation that the
     description of a custom subagent (the project's, yours or a plugin's) covers, such
     as tests written here with a test-writing subagent installed, to the same section:
     one dated `undelegated:` line each, naming the work and the subagent, such as
     `- 2026-12-22 — undelegated: wrote the importer's tests; test-writer`. Leave out
     work I asked you to do here. It is a record for /retro, not a correction. With no
     active plan, give the lines in your closing message instead.
2. Plan close-out: if the active plan's last stage is finished and every Definition of
   Done item passes, or is pending until merge (such as the review), close the plan.
   - Set its Status line to `**Status:** done (YYYY-MM-DD) — <outcome>`: today's date and
     a one-line outcome, naming any stage that was cut or deviated.
   - Mark every stage `[done]`, giving a cut stage a deviation note that says so, and
     tick each completed step. Then confirm with
     `grep -nE '\[current\]|\[not started\]|^[[:space:]]*[-*] \[ \]' <plan>` that nothing
     is left but skipped steps. A skipped step stays unticked, with a deviation note.
   - Clear the active-plan pointer where CLAUDE.md says it lives (by default the
     backlog's Now section), so it names no plan.
   - Create archive/ in the plans folder (docs/plans/ by default) if it is missing, then
     move the file there with `git mv`, or, if the plan was never committed, with `mv` and
     then `git add` the new path. Either stages the move at once: offer to commit it next,
     with the plan's other closing edits, before anything else is staged.
3. Pointer summary: one line naming which artefacts this session touched and where
   things landed — not a re-narration of the work.
4. Suggest a session name mirroring the active plan, or the one just closed (e.g.
   add-importer), so the session and plan cross-reference.

Produce all of the above yourself from the session and git history. Do not rely on the
native /recap — it may be unavailable in this environment.
