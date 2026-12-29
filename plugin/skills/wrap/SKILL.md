---
name: wrap
description: Close out the session — confirm durable records are current, close a finished plan, then name it and say what landed and what is left open.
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
     description of a custom subagent (the project's, mine or a plugin's) covers, such
     as tests written here with a test-writing subagent installed, to the same section:
     one dated `undelegated:` line each, naming the work and the subagent, such as
     `- 2026-12-22 — undelegated: wrote the importer's tests; test-writer`. Leave out
     work I asked you to do here. It is a record for /retro, not a correction. With no
     active plan, give the lines in your closing message instead.
   - Unfinished work: list each thing I asked for that isn't finished, and each step either
     of us said is still to do, leaving out what was done, dropped or overtaken. For each
     that no file or issue records yet, propose one line: in the active plan when it belongs
     to a stage still to finish, otherwise in the backlog (docs/backlog.md by default), in
     the format its header or existing lines use. With no backlog, ask me where it should
     go. An item held only in a plan that step 2 will close counts as unrecorded: propose it
     for the backlog. Propose nothing for a Definition of Done item that is pending until
     merge, or for the merge itself. If I decline a line, don't add it, and don't propose it
     again this session.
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
3. Closing lines: once I have answered every write and commit offered above, or there was
   none to offer, end your message with these three lines, as a list. Anything else the
   steps above put in your closing message goes before them.
   - `Name:` a session name for the work this session did: a plain phrase of two to six
     words in sentence case, such as `Importer retry on timeout`. Make it specific enough to
     tell this session from others on the same plan, so name the outcome, not the plan or a
     stage number. If the session did several things, name the main one.
   - `Landed:` which artefacts this session touched and where things landed, with the path
     of the plan it worked on, if any (its archive path if step 2 moved it) — not a
     re-narration of the work.
   - `Left open:` every item of these four kinds, each in a few words, on the one line with
     semicolons between them. With nothing open, write `none`.
     - Unfinished work from step 1, with the file or issue that records it, such as
       `retry on timeout (docs/backlog.md)`, or with `not recorded` when nothing does, as
       when I declined the line. A plan closed in step 2 doesn't count as a record.
     - A live plan's remaining stages, as one item naming the current stage and the plan
       file.
     - Definition of Done items pending until merge, and the merge, as one item with the
       branch or pull request, such as `review and merge (feat/add-importer)`.
     - Changes this session made that are still uncommitted (check `git status`), whether I
       declined a commit or none was offered, as one item with their state, such as
       `plan archive move (staged, not committed)`.

Produce all of the above yourself from the session and git history. Do not rely on the
native /recap — it may be unavailable in this environment.
