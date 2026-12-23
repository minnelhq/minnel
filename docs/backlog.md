# Backlog

Ordered top to bottom; the top item is what gets picked up next. Tag each — type
(feat/fix/debt/chore), value (H/M/L), effort (H/M/L) — with a one-line *why now*. Next is grouped
under a heading for the release each item is meant for, earliest first, then Unscheduled; Later is
never grouped by release. When an item ships, move its user-facing outcome to
`CHANGELOG.md [Unreleased]` and delete the line here (§8). Now is the active-plan pointer: it names
the plan's file, with no stage count, or reads "(none — no active plan)". British English; dates
ISO YYYY-MM-DD.

## Now (this plan)
- (none — no active plan)

## Next
- (none)

## Later / maybe
- Rituals keep the architecture document — feat · value M · effort M — `docs/architecture.md` is
  the one layer of context architecture (§1) that no ritual writes or reads. `/minnel:scaffold`
  leaves the template's two pointers to it in `CLAUDE.md` and writes no file, so a new project
  starts with a link to nothing. The only check is the retro's audit, which lists the path as
  missing at a plan's end. Once the file exists, no step asks whether a change made it stale:
  `/minnel:plan` reads the invariants and the active plan, and the reviewer reads `CLAUDE.md` and
  the Definition of Done. Candidates, cheapest first: scaffold writes a skeleton (components,
  data model, rationale) or drops the pointers when the project wants none; `/minnel:plan` reads the
  document for a structural task; `/minnel:wrap` asks whether the session changed what it
  describes, as it asks about decisions. Decide first whether a small project needs the file at
  all. No stale architecture document has been recorded as costing a session anything.
- A `/minnel:vacuum` skill sweeps auto memory across projects — feat · value L · effort M — the
  retro audits only the folder of the project it runs in, so nothing looks across the folders under
  `~/.claude/projects/`. Two kinds of leftover build up there. A note saved in a project it isn't
  about is indexed where it doesn't apply and never recalled where it does. A folder of one or two
  notes is left by a scratch workspace or a project no longer worked on. On one machine
  (2026-12-23), 16 projects had a folder: six held at most two notes, and two notes sat in the
  wrong project. The skill would list each candidate and where it belongs (another project's
  folder, the user's rules, or nowhere), and change nothing until approved. Check first that a
  skill can read other projects' folders without a prompt for each, and what it adds to Claude
  Code's own memory checks, which the field notes cover. No cost has been measured beyond a few
  index lines loaded in each session.

## Parked (with reason)
- (none)
