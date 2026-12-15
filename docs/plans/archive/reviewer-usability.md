# Plan: Set the reviewer apart and cut what a review costs   (approved 2026-12-15)

**Status:** done — all five stages, 2026-12-15; two live runs moved to the backlog

## Goal
Make `minnel:code-reviewer` easy to tell apart from Claude Code's built-in `/code-review`, give it
a command of its own, and lower what each review costs without losing findings.

Why: users take the two reviewers for one. Their names are close, and only the `/code-review`
commands show when a user types `/`; the engineering plugin adds a third,
`/engineering:code-review`. The reviewer's description is written for Claude, not for the user
who reads it in `/agents`. And a light review spends most of its tokens before it reads the diff:
on 2026-12-15, light reviews of small diffs used 34–35k tokens with one or two tool calls, and a
thorough one used 82k.

Each stage merges on its own branch. Write the status as it will read after that merge (Appendix
D): the stage's last commit names the next stage.

## Out of scope
- Renaming the agent. A rename would orphan each adopter's reviewer memory, whose folder carries
  the name, and break the working agreements that cite it.
- Dollar figures in review reports: prices change, and on a subscription the tokens count against
  usage limits rather than being billed.
- The engineering plugin's `/engineering:code-review`, beyond naming it in the docs.
- Cutting a release or raising the plugin version.

## Models
A suggestion per stage, from what each asks for; these are judgements, not measured runs.
Reviewers keep the model the project's rules give them.

| Stage | Model | Why |
|---|---|---|
| 1 | Sonnet 5.5 | Settled wording in two places, checked by Check E and the consistency hook. A wider rewrite of the description would move it to Opus 5.5. |
| 2 | Opus 5.5 | Measuring is mechanical, but pruning memory turns on judging which notes still hold. If the start-up cost turns out not to come from the notes, the stage shrinks and Sonnet 5.5 would do. |
| 3 | Opus 5.5 | A new skill and appendix letter, with design choices: who may run it, what moves out of the description. |
| 4 | Opus 5.5 | A trial with a go/no-go decision on its figures. |
| 5 | Opus 5.5 | Judging whether a cheaper model's findings match is the stage; the edits that follow are small. |

---

## Stage 1 — Set the reviewer apart from `/code-review`   [done 2026-12-15]
- [x] Open the agent's description with what only it does, a pre-merge review against the
      Definition of Done, in place of "Expert code review specialist", and say a bug hunt is
      `/code-review`'s job. Same edit in Appendix A's copy — files:
      `plugin/agents/code-reviewer.md`, `docs/appendices/subagents.md`
- [x] A short paragraph in `docs/plugin.md` on when to use the reviewer and when the built-in
      `/code-review`, saying a `/code-review` run is not the pre-merge review. Name
      `/engineering:code-review` there too, once its plugin is confirmed public; otherwise say
      other plugins may add a `/code-review` of their own — files: `docs/plugin.md`
- [x] Changelog line under Unreleased — files: `CHANGELOG.md`
- Acceptance: the description's first sentence says what sets the reviewer apart; Check E passes
  for Appendix A; the consistency hook passes on `docs/plugin.md`; the strict site build passes.

## Stage 2 — Measure and cut the reviewer's start-up context   [done 2026-12-15]
- [x] Find what a reviewer run loads before it reads the diff: the agent prompt, the
      `CLAUDE.md` files and rules, and its memory (the index alone or every note). Check
      Claude Code's docs for how `memory: project` loads notes, and record the version.
- [x] Measure a baseline: a low-effort review of a one-line Markdown change, tokens as the app
      reports them. Run it twice, and record both figures with the Claude Code version.
- [x] Not needed, the notes aren't the cost (Decisions). If the notes are a large share: merge
      and prune this repo's 31 notes (about 110 KB on 2026-12-15), keeping every defect class
      that still holds, and update the index — files: `.claude/agent-memory/minnel-code-reviewer/`
- [x] Not needed, only the index loads (Decisions). If loading every note is how memory works,
      add a total budget for notes to the agent's memory guidance beside its 5 KB per note, in
      both copies — files: `plugin/agents/code-reviewer.md`, `docs/appendices/subagents.md`
- [x] Not needed: nothing changed to measure again. Measure again the same way, and record the
      figures in Decisions.
- Acceptance: before and after figures recorded with the Claude Code version; no note the
  reviewer relied on in the last month is lost without a reason in Decisions; if the notes turn
  out not to be the cost, Decisions says what is, and the stage ends there.

## Stage 3 — A `/minnel:premerge` skill   [done 2026-12-15]
- [x] Decide whether Claude may run it unasked. It reports and changes nothing, like
      `/minnel:accept`, and the working agreement asks Claude to run the review before a merge,
      so the default is no `disable-model-invocation` key. Record the decision; if so, add
      `premerge` to `CLAUDE_RUN_SKILLS` in the consistency hook and update the "six of its eight
      skills" count — files: `.claude/hooks/docs-consistency.sh`, `docs/plugin.md`
- [x] Write the skill: work out the range from the merge base; propose a depth with its reason;
      gather the recorded check results from the plan or PR description; start
      `minnel:code-reviewer` with them; report its duration and tokens — files:
      `plugin/skills/premerge/SKILL.md`
- [x] Move the procedure in the agent's description (depth, re-runs, records) into the skill, so
      the description fits on a line in `/agents`. Same edit in Appendix A — files:
      `plugin/agents/code-reviewer.md`, `docs/appendices/subagents.md`
- [x] A new appendix for the command, with the `add-section` skill, since letters are
      append-only; add its Check E pair — files: `docs/appendices/skills-and-commands.md`,
      `docs/appendices/README.md`, `.claude/hooks/docs-consistency.sh`, and every A–Q range
      the skill finds
- [x] Name the command where the plugin's skills are listed: `docs/plugin.md`,
      `plugin/README.md`, `README.md`, and the working agreement's review rule in the template
      and the scaffold's copy, if it names how to start the review.
- [x] Changelog line under Unreleased.
- Acceptance: on a sample branch, `/minnel:premerge` starts the reviewer on the right range at the
  proposed depth and reports duration and tokens; Check E passes for the new appendix and
  Appendix A; `all-awks.sh` and both `claude plugin validate` runs pass; the strict site build
  passes; one live run in the CLI and the desktop app recorded with the Claude Code version.

## Stage 4 — Hand the bug hunt to the built-in `/code-review`   [done 2026-12-15]
- [x] Check `/code-review` in the current Claude Code: its targets, levels, output, and whether
      it starts subagents at `medium` and `high`. Record the version.
- [x] Trial on two merged branches, one script change and one guard change: the reviewer alone,
      against `/code-review` at the matching level plus the reviewer briefed with its findings
      and told to skip its generic code checks. Compare findings and tokens.
- [x] Decide on the figures, in Decisions. If it doesn't pay, the stage ends there.
- [x] If it pays (for thorough reviews only; Deviations): `/minnel:premerge` runs `/code-review` at
      `medium` for a standard review and `high` for a thorough one, on the branch range and never
      with `--fix`, and passes its findings into the brief; a light review doesn't run it. Without
      the built-in, the reviewer does the hunt as now. The agent's prompt skips its generic code
      checks when given `/code-review` findings, in both copies — files:
      `plugin/skills/premerge/SKILL.md`, the new appendix, `plugin/agents/code-reviewer.md`,
      `docs/appendices/subagents.md`
- [x] Changelog line under Unreleased, if it ships.
- Acceptance: trial figures and the decision recorded; if it ships, one report merges the two
  sets of findings without duplicates, Check E and the validations pass.

## Stage 5 — Light reviews on a cheaper model   [done 2026-12-15]
- [x] Re-run three earlier light reviews on Sonnet 5.5 and on Haiku 5.5, with the same briefs,
      and compare their findings and tokens with the recorded runs.
- [x] Decide on the figures, in Decisions. If neither matches, the stage ends there.
- [x] If one matches: `/minnel:premerge` passes that model for a light review, unless the
      project's working agreement names a reviewer model, which wins. Say so in the skill and
      the new appendix, and in `docs/plugin.md`.
- [x] Changelog line under Unreleased, if it ships.
- Acceptance: comparison recorded; if it ships, a light review runs on the chosen model and a
  working agreement's own model still wins; Check E and the validations pass.

---

## Deviations
- All five stages shipped on one branch, together with the commit-msg hook and bash-guard work
  already on it, in place of a branch per stage: they were done in one session, and the
  review covered them as one range.
- The skill was renamed from `review` to `premerge` after the review below: Claude Code uses
  `/review` as an alias of its built-in `/code-review`, so the bare name would have run the bug
  hunt, and an Appendix R copy at `.claude/commands/review.md` would have taken it over. This
  file uses the new name throughout, except where the Stage 3 live run quotes what ran.
- Review of c48596f..440c06a: thorough (`effort: high`), Opus 5.5, 5 min 37 s, 139k tokens, 46
  tool calls. No Critical; six Warnings: the name clash; `/code-review` takes a range; nothing
  made the reviewer wait for a background `/code-review`; "only reports" against the run's
  record; two stale stance passages in §4 and §10; and this plan's state. Five Suggestions on
  wording and layout. All fixed in the commit after it, the Warnings with wording of my own.
- Stage 5 also changes the reviewer-model placeholder in the template and the scaffold's copy,
  and the scaffold's default for that question: both said the reviewer runs on the main
  session's model, which no longer holds for a light review.
- Stage 5 checks, run on the tree of the Stage 5 commit with Claude Code 2.1.346: the
  consistency hook passed on every edited file, Check E included for Appendix R and the
  template pair; `all-awks.sh` passed 375 cases under awk, mawk and gawk; both
  `claude plugin validate` runs passed; `uv run zensical build --strict` passed.
- Stage 4 ships `/code-review` for thorough reviews only, not at `medium` for standard ones: the
  trial covered two thorough reviews, and a Later item proposes a standard-review trial. The
  skill first ran it only on a review of the whole branch, on the belief that it takes a branch
  or PR and not a commit range; the review above found the docs say it takes a range, and the
  skill now passes the review's range.
- Stage 4 checks, run on the tree of the Stage 4 commit with Claude Code 2.1.346: the
  consistency hook passed on every edited file, Check E included for Appendices A and R;
  `all-awks.sh` passed 375 cases under awk, mawk and gawk; both `claude plugin validate` runs
  passed; `uv run zensical build --strict` passed.
- Stage 3 checks, run on the tree of the Stage 3 commit with Claude Code 2.1.346: the consistency
  hook (this worktree's copy, which holds the new Check E row) passed on every edited file, and
  failed as it should on a one-word change to `plugin/skills/premerge/SKILL.md` alone;
  `all-awks.sh` passed 375 cases under awk, mawk and gawk; both `claude plugin validate` runs
  passed; `uv run zensical build --strict` passed.
- Stage 3 live run in the CLI, Claude Code 2.1.346 with `--plugin-dir ./plugin`, when the skill
  was still named `review`: `/minnel:review light 7dd99bc^..7dd99bc` reviewed that range at light, found no Critical or
  Warning, and reported 9.0 s and 34,935 tokens; the `-p` session as a whole cost $0.30 on
  Sonnet 5.5. The desktop-app run, and a thorough run in an interactive session, where
  `/code-review` runs in the background, are left to the backlog: the desktop run needs the
  edited copy installed as `CONTRIBUTING.md` describes, which changes the maintainer's
  installs.
- Stage 1 checks, run on the tree of the Stage 1 commit with Claude Code 2.1.346: the consistency
  hook on the four edited files passed; `uv run zensical build --strict` passed; `all-awks.sh`
  passed 375 cases under awk, mawk and gawk; both `claude plugin validate` runs passed.

## Decisions
- 2026-12-15 — Light reviews run on Sonnet, passed by `/minnel:premerge`; a working agreement's
  reviewer model wins — because Sonnet 5.5 found every Warning the recorded runs found, with
  fewer tokens at half Opus 5.5's price per token, and Haiku 5.5 did not. Replays at effort
  `low`, Claude Code 2.1.346, each in a scratch worktree at the reviewed head, with a no-memory
  brief, against light reviews recorded earlier on 2026-12-15 on Opus 5.5:
  - `c701c09..039ddd9` (Opus: 35k tokens; a Warning for the stub overwriting a hook, and
    Suggestions for an old branch failing at `exec` and a mis-scoped sentence). Sonnet: 8 s,
    27.8k, both the Warning and the `exec` failure, as Warnings. Haiku: 18 s, 34.8k, neither;
    a Warning that `--git-common-dir` is relative, which is false, since the path is relative
    to the directory the command runs in.
  - `039ddd9..6e38355` (Opus: 34k; Suggestions for `[ -x ]` skipping silently and a repeated
    sentence). Sonnet: 12 s, 28.9k, the `[ -x ]` skip, as a Warning. Haiku: 19 s, 35.4k,
    neither, and Bash was refused part-way.
  - `7dd99bc^..7dd99bc` (Opus: 35.0k and 35.7k; nothing, or one wording Suggestion). Sonnet:
    10 s, 30.7k, nothing. Haiku: did not review: it chained git commands that `claude -p`
    refused, and stopped.
- 2026-12-15 — Hand the bug hunt to `/code-review high` for thorough reviews — because in the
  trial the pair found real bugs the reviewer alone missed, and the reviewer's verdicts kept
  each finding once. Trial, Claude Code 2.1.346, every run on Sonnet 5.5 in `claude -p`, on the
  whole diff of two merged branches replayed as uncommitted changes in scratch worktrees: #77
  (a check-hook script change) and #22 (a git-guard change). `/code-review`'s description says
  only `max` and `ultra` start many reviewer subagents. It takes a diff, branch, path, PR or
  revision range (the range per the review in Deviations), at a level from `low` to `max`, and
  reports findings with a severity.
  - Reviewer alone at `high`: #77 $0.49, 110 s, 63.6k subagent tokens; #22 $0.62, 128 s,
    73.9k. Both missed a script bug: #77's hook reports green after a different file passes,
    and #22's `-a` check blocks a commit whose message holds ` -a`.
  - `/code-review high`: #77 $0.31, 64 s; #22 $0.42, 97 s. It found those bugs and the
    uncapped command echo, but none of the stale doc claims, missing live run or untested
    budget the reviewer flagged, and it raised two findings the reviewer later rejected or
    downgraded.
  - Reviewer briefed with them and told to skip its generic checks: #77 $0.57, 145 s, 69.7k;
    #22 $0.52, 102 s, 65.4k. It confirmed, re-rated or rejected each and added the Definition
    of Done findings. Pair total: $0.88 and $0.94, 1.5 to 1.8 times the reviewer alone. Skipping
    the generic checks did not cut the reviewer's own tokens.
- 2026-12-15 — Claude may run `/minnel:premerge` unasked: no `disable-model-invocation` key, and
  `premerge` joins `CLAUDE_RUN_SKILLS` — because it changes no file except the plan's record of
  the run, and never edits a PR, much as `/minnel:accept` only reports; and the working agreement
  asks Claude to run the review before each merge.
  It is a skill, not a ritual: the "six rituals" counts stay, and the skill count goes to nine.
- 2026-12-15 — The appendix is R, in `skills-and-commands.md`, the next free letter.
- 2026-12-15 — Stage 2 ends after measuring: the memory notes aren't the start-up cost — because
  a `memory: project` subagent loads only the first 200 lines or 25 KB of its `MEMORY.md` (4.5 KB
  here) and reads the notes on demand (Claude Code docs, sub-agents and memory pages, fetched
  2026-12-15; Claude Code 2.1.346). Two light reviews of the one-line change 7dd99bc each started
  at 23,869 tokens before their first tool call, ran 11 s and 13 s with two tool calls, and were
  reported as 35.0k and 35.7k tokens, the context at their last turn. Most of the start is what
  every subagent loads: the tool definitions, the agent prompt (6 KB) and the `CLAUDE.md` files and
  rules of every level, about 53 KB in this checkout, user level included. The Later item on
  `omitClaudeMd` is the lever left; it needs a trial, since the reviewer checks the invariants
  those files state.
- 2026-12-15 — Name `/engineering:code-review` in `docs/plugin.md` — because its plugin is public:
  `anthropics/knowledge-work-plugins`, Apache-2.0, plugin name `engineering`, version 1.2.1.
- 2026-12-15 — Keep the agent's name — because a rename orphans adopters' reviewer memory and
  breaks the working agreements that cite it; Stage 1 and Stage 3 separate the two reviewers
  instead.
- 2026-12-15 — Stages 4 and 5 are trials that may end without shipping — because handing work to
  `/code-review` could cost more than it saves, and a cheaper model could miss findings.

## Corrections
- 2026-12-15 — retro: 1 escaped of 4 fixes since 534b56d, up to the next plan at daf5b3f;
  f623372 repairs e533267's small-teams audience text
