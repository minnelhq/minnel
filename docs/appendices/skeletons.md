# Methodology appendices — document skeletons

Drop-in document skeletons for the methodology — plan, Definition of Done, backlog, ADR, changelog, and the security checklist. Companion to `../methodology.md`; the full index is in this directory's `README.md`.

## Appendix D — plan file with folded status

The plugin's `/minnel:scaffold` skill writes this skeleton into a project's `docs/plans/README.md`.

`docs/plans/<task-name>.md`

```markdown
# Plan: <task name>   (approved YYYY-MM-DD)

**Status:** in progress — Stage 2 of 3
<!-- The active-plan pointer (e.g. in CLAUDE.md, docs/plans/README.md, or your backlog) names this file. -->

## Goal
<one or two sentences>

## Out of scope
- <thing we are deliberately not doing>

---

<!-- Stage markers: [done], [current], [not started]. A date may follow done: [done YYYY-MM-DD]. -->
## Stage 1 — <name>   [done]
- [x] <step> — files: <paths>
- [x] <step>
- Acceptance: <how we knew the stage was done>

## Stage 2 — <name>   [current]
- [x] <step>
- [ ] <step> — files: <paths>
- Acceptance: <criteria for this stage>

## Stage 3 — <name>   [not started]
- [ ] <step>
- Acceptance: <criteria>

---

## Deviations
- YYYY-MM-DD, Stage 2 — changed X because Y.
- YYYY-MM-DD — review: <depth>, <base>..<head>, <duration>, <tokens> tokens, <outcome>
  - <severity> · <file> · <what it found>
  <!-- The premerge ritual adds a `review:` line for each run, with one line under it for each finding; the retro reads them. -->

## Decisions
- YYYY-MM-DD — <decision> — because <reason>.
  <!-- If architecturally significant and costly to reverse, promote to docs/design/ as an ADR. -->

## Corrections
- YYYY-MM-DD — <what you had to correct Claude on>
  <!-- The wrap ritual adds each session's; the retro reads them all, proposes fixes and, while the plan is active, prunes what they settle. A dated `retro:` line records the retro's escaped-defect count, not a correction, and a dated `undelegated:` line work the session did itself that a subagent covers. -->
```

Active-plan pointer: one line naming the plan file, in the one place `CLAUDE.md` names (§3). By
default that is the backlog's Now section (Appendix F). Without a backlog, `CLAUDE.md` carries it:

```markdown
## Active plan
docs/plans/<task-name>.md
```

When each stage merges on its own branch, write the status as it will read after that merge: the
stage's last commit names the next stage, in the status line and the stage markers. Record
"awaiting review" in the pull request, not the plan, or the plan on the main branch goes stale at
each merge.

On completion, set `**Status:** done (YYYY-MM-DD)`, clear the active-plan pointer, and move the
file to `docs/plans/archive/`. The plan stays versioned as project history; only its location
changes, so `docs/plans/` shows just what is live. `/wrap` (Appendix N) closes a finished plan this
way.

## Appendix E — Definition of Done

The plugin's `/minnel:scaffold` skill writes this to a project's `.claude/rules/definition-of-done.md`.

`.claude/rules/definition-of-done.md`

```markdown
# Definition of Done

A change is not done until ALL of these hold. Do not report a task complete
until you have checked each one and can say which command or evidence confirms it.

- [ ] Builds cleanly (`<build command>`).
- [ ] Tests pass, including new tests for the changed behaviour (`<test command>`).
- [ ] `minnel:code-reviewer` subagent (`code-reviewer` if you copied Appendix A) run on the
      final branch diff before merge, with no Critical findings outstanding; skipped for a
      trivial branch if the project's working agreement names what counts. Until the branch is
      ready to merge, report this item as *pending*, not FAIL. Before it runs, record each
      command this list names that you ran, with its result and the commit it ran on (for a
      run made before committing, the commit that holds that tree), in the plan's Deviations
      or the PR description. While the files a command checks are unchanged, the reviewer
      cites that record rather than run the command again.
- [ ] No new lint/format violations (`<lint command>`).
- [ ] Project invariants in CLAUDE.md still hold.
- [ ] Active plan in `docs/plans/` updated: current stage advanced, items ticked or deviations recorded.
- [ ] Docs/comments updated if the public surface changed.

If any item cannot be met, stop and say so rather than working around it.
```

## Appendix F — `docs/backlog.md` skeleton

The plugin's `/minnel:scaffold` skill writes this to a project's `docs/backlog.md`.

Its sections follow the Now–Next–Later roadmap [Janna Bastow devised at ProdPad](https://www.prodpad.com/blog/invented-now-next-later-roadmap/). Now is the active plan. Next is ordered, and may group its items under the release they are meant for. Later is deliberately undated, because the far end of a backlog can't keep promises, so promise a release only for what is in Next. The backlog is then the roadmap anyone reading the repository sees, and `/triage` (Appendix P) keeps it current.

```markdown
# Backlog

Ordered top to bottom. The top item is what gets picked up next.
Tag each item — type: feat/fix/debt/chore, value: H/M/L, effort: H/M/L — and a
one-line "why now". Optional ID (BL-NN) only if you want plans or commits to
reference items. Next may group its items under a heading for the release they are
meant for ("### <version>"), earliest first, with the rest under "### Unscheduled";
the release ritual lists any item still under a version's heading when that version
is cut. Later is never grouped by release. When an item ships, move its user-facing
outcome to CHANGELOG.md (Unreleased), then delete the line here. Now names the
active plan's file, and reads "(none — no active plan)" when no plan is live.

## Now (this plan)
- [ ] <item> — plan: docs/plans/<task-name>.md — feat — value: H, effort: M — why now: <reason>

## Next

### <version>
- [ ] <item> — fix — value: M, effort: L — why now: <reason>

### Unscheduled
- [ ] <item> — feat — value: M, effort: M — why now: <reason>

## Later / maybe
- <item> — debt — <one line; deliberately not committing yet>

## Parked (with reason)
- <item> — parked YYYY-MM-DD because <reason>
```

## Appendix G — ADR skeleton

The plugin's `/minnel:scaffold` skill writes this skeleton into a project's `docs/design/README.md`.

`docs/design/NNNN-<slug>.md`. Write one only when the decision is costly to reverse and likely to be questioned later; lighter decisions stay in the plan file's decision log.

```markdown
# ADR NNNN — <title>

**Status:** accepted   **Date:** YYYY-MM-DD
<!-- later: superseded by ADR-NNNN -->

## Context
<the forces at play; what made this decision necessary>

## Decision
<what we chose, stated plainly>

## Consequences
<what this makes easier, what it makes harder, what we are now committed to>

## Alternatives considered
- <option> — rejected because <reason>
```

## Appendix H — `CHANGELOG.md` skeleton (repo root)

The plugin's `/minnel:scaffold` skill writes the header and an empty `[Unreleased]` section to a project's `CHANGELOG.md`.

The default format: Keep a Changelog, with SemVer versions and ISO dates; name yours, and the commit style its entries are drafted from, in your conventions. Keep `CHANGELOG.md` at the repo root, the one deliberate exception to the `docs/` rule, because tools and readers expect it there.

The changelog is curated by hand from drafts, not generated from `git log`: `/release` (Appendix M) drafts Unreleased entries from the finished plan and its commits, and you curate them, or the `commit-msg` hook (Appendix Q) has each `feat` or `fix` commit carry its own line. The changelog says *what changed, user-facing*; the plan's decision log says *why, internally*; an ADR says *which architectural choice, and its consequences*.

```markdown
# Changelog

All notable, user-facing changes. Format: Keep a Changelog; versions follow SemVer.

## [Unreleased]
### Added
- <new feature an installer or user would notice>
### Fixed
- <bug fix>

## [0.2.0] - YYYY-MM-DD
### Added
- <feature>
### Changed
- <behaviour change>
### Removed
- <removed feature>

## [0.1.0] - YYYY-MM-DD
### Added
- Initial release.
```

## Appendix O — security checklist

Run when you add a tool, plugin or MCP server, change permissions, or before you distribute — not every task. Each item is the actionable form of a thread in the trust boundary (§11).

- [ ] **Secrets** — none in tracked files, `CLAUDE.md`, or pasted context; keys in environment / OS keychain / secret manager; `.gitignore` and the gitignored local-notes convention cover private material; `/security-review` clean on the diff, and the `code-reviewer` finds no secrets or personal data in the diff or commit messages.
- [ ] **Least privilege** — each subagent's `tools` list is the minimum it needs; permission mode is `acceptEdits` on a branch or worktree, not `bypassPermissions`; deny rules cover the paths and commands that must never run; Bash sandboxing in force where available.
- [ ] **Guards wired** — `PreToolUse` bash-guard (destructive commands, skipped git hooks) and git-guard (blanket staging, a prompt before each push) present and firing.
- [ ] **Untrusted content** — nothing auto-acts on fetched, tool-returned, issue or PR text without a human at the irreversible or outward-facing step; external content is treated as data, not instructions.
- [ ] **Third-party trust** — every installed plugin and MCP server is from a reviewable, trusted source, vetted before install; first-use trust prompts read, not clicked through.
- [ ] **Hooks reviewed** — no unreviewed hook in a cloned `.claude/`; hook scripts are yours or audited.
