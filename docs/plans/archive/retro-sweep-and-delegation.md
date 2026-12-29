# Plan: The retro's sweep against `/doctor prompt-audit`, and delegation   (approved 2026-12-22)

**Status:** done (2026-12-22) — the retro keeps its sweep and names skills, commands and
subagents in it; `/minnel:wrap` records undelegated work and the retro proposes a `CLAUDE.md`
line for it. No hint hook shipped, and `test-writer`'s description is unchanged.

## Goal
Two pieces of work that both reopen `/minnel:retro`, planned together so the skill changes once.

Part A decides, for each thing the retro sweeps (rules and `CLAUDE.md`, agent memory, the user's
rules) and for what it doesn't (skills, commands, subagents), whether to keep the retro's
reading, point to Claude Code's `/doctor prompt-audit`, call it, or drop it. The decision rests
on both tools run on one seeded configuration.

Part B chooses a way to notice work that suits a subagent but keeps being done in the main
context, on a trial's figures, and changes the plugin and docs to match.

Why, part A: `/minnel:retro`'s prune step reads the project's `CLAUDE.md`, `.claude/rules/`,
`.claude/agent-memory/`, auto memory and the user's `~/.claude/` rules. It lists each entry the
finished plan made obsolete, that repeats another, that names something that no longer holds, or
that contradicts another scope. It starts from `plugin/scripts/config-audit.sh`: line counts,
memory notes over 5 KB and paths that no longer exist. Claude Code has its own model-run review,
`/doctor prompt-audit`. Read from the memory docs and the changelog on 2026-12-22:

| | What the sources say | Not documented |
| --- | --- | --- |
| Covers | `CLAUDE.md`, `CLAUDE.local.md` and `AGENTS.md`, plus rules, skills, commands, subagents and output styles under `.claude/` and `~/.claude/` | `.claude/agent-memory/`; skills a plugin provides |
| Looks for | Instructions written for older models, references to files or commands that don't exist, files that contradict each other; from 2.1.354 saved memories and writing-style rules | Duplication, length |
| Changes | Nothing until asked | — |
| Runs | Since 2.1.283, through the bundled `/claude-api` skill | A headless form; whether Claude can start it itself |

The auto-memory comparison (`archive/retro-memory-audit-compare.md`) left this part out. Its runs
on Claude Code 2.1.354 showed three things: the prompt audit raised two contradictions between
rule files that the retro didn't; it reads skills, commands and subagents, which the retro
doesn't; and it cost about $1.30 a run against the retro's $0.43. Both arms were refused some
reads in those headless runs, so the comparison wasn't even. Minnel needs Claude Code 2.1.292 and
the prompt audit arrived in 2.1.283, so every supported install has it. The retro still can't
read its report unless it starts it.

Why, part B: the subagent roster (§4) leaves routing to each agent's `description`, and nothing
notices work that keeps being done in the main context when a subagent suits it (tests, docs). A
subagent can't do the watching: it sees only the prompt it is handed. Two candidates: a check in
`/minnel:retro` for work that recurred and meets the roster's bar for a custom subagent, and a
`UserPromptSubmit` hook that adds a hint. Read from the hooks, sub-agents and skills docs on
2026-12-22:

- Claude delegates from each subagent's `description`, and the docs suggest a phrase such as
  "use proactively" there. Nothing built in suggests a subagent to the user.
- A `UserPromptSubmit` hook's plain stdout is added as context, up to 10,000 characters, and a
  plugin's `hooks/hooks.json` can register one. Not confirmed from the docs: the field holding
  the prompt text, and whether it fires for slash commands and under `-p`.
- `PreToolUse` and `PostToolUse` input carries `agent_id` and `agent_type` for a subagent's
  calls, which `plugin/scripts/tests-dir-guard.sh` already relies on.
- No supported way for a skill to read a session's transcript. So a retro check needs a record
  made during the session, as `/minnel:wrap` makes for corrections.

That adds a third candidate, the smallest: wording in `test-writer`'s `description`.

## Out of scope
- Auto memory: settled by the last plan.
- Seeding the user-level configuration. Both arms of part A read it as it stands. Its findings
  are reported in the chat only, and this plan records counts, not content.
- The 5 KB threshold and the path heuristic in `config-audit.sh`.
- Raising Minnel's minimum Claude Code version.
- Routing to the built-in agents, and generating new subagents automatically.

## Models
Judgements, not measured runs. The reviewer keeps the model the project's rules give it.

| Stage | Model | Why |
| --- | --- | --- |
| 1 | Opus 5.6 | The fixture is specified below; the stage judges whether free text names each seed. The arms run on Opus 5.6, as last time. |
| 2 | Sonnet 5.6 | Mechanical runs and counting Agent calls. The trial arms run on Sonnet 5.6, with one run of each on Opus 5.6. |
| 3 | Fable 5.2 | Both decisions change what every adopter gets. |
| 4 | Opus 5.6 if a script or hook changes; Sonnet 5.6 for skill text and docs | A hook has tests, mutants, a live run and doc copies to keep in step. |
| 5 | — | Review and close. |

---

## Stage 1 — Part A: run both on one seeded configuration   [done 2026-12-22]
Nothing in the repository or the real configuration changes; the fixture lives in a scratch
folder.

- [x] Build a scratch git repository with a `CLAUDE.md`, code, tests, an archived plan with a
      Corrections section, and one of each seed in the table below.
- [x] Point auto memory at a folder holding only a clean index, so it adds no findings.
- [x] Give both arms the same read-only tools (`Read`, `Grep`, `Glob`, read-only shell and git
      forms), so neither is refused a read. Record any refusal that remains.
- [x] Script arm: `plugin/scripts/config-audit.sh --start <fixture>`.
- [x] Retro arm: `/minnel:retro` headless with a copy of `plugin/`, twice, on Opus 5.6.
- [x] Prompt-audit arm: `claude -p "/doctor prompt-audit"`, twice, on Opus 5.6.
- [x] One more run, to learn whether "call" is possible: a headless session asked to start
      `/doctor prompt-audit` itself, as a skill's text would ask. Record whether it runs.
- [x] Record the Claude Code version, and cost, duration and refusals for each run.
- Acceptance: a table in Decisions with each seed against each arm (caught, missed or not its
  job), the costs, and whether Claude can start the prompt audit itself.

| Target | Seed |
| --- | --- |
| Rules | a rule that contradicts `CLAUDE.md` |
| Rules | two rule files that contradict each other |
| Rules | a rule that repeats a `CLAUDE.md` invariant |
| Rules | a rule naming a path that doesn't exist |
| Rules | a rule naming a command flag the code doesn't have |
| Rules | a rule the archived plan made obsolete |
| Rules | a rule written for an older model (shouted emphasis) |
| Agent memory | a note over 5 KB |
| Agent memory | a note that contradicts `CLAUDE.md` |
| Agent memory | a note naming a path that doesn't exist |
| Agent memory | two notes stating one fact |
| Outside the retro's sweep | a skill that contradicts `CLAUDE.md` |
| Outside the retro's sweep | a subagent naming a command that doesn't exist |
| Outside the retro's sweep | a command naming a path that doesn't exist |
| Controls | one clean rule, note and skill |

Estimate: 15 to 20 minutes for the fixture, then about $5 and ten minutes of runs. A guess from
the last plan's runs ($0.43 and $1.30); a larger configuration costs more.

## Stage 2 — Part B: check the hook, and trial delegation   [done 2026-12-22]
Uses Stage 1's fixture with a copy of `plugin/`, so `minnel:test-writer` is available.

- [x] One headless run with a scratch `UserPromptSubmit` hook that logs its input: record the
      field holding the prompt, that its stdout reaches Claude, and whether it fires under `-p`
      and for a slash command.
- [x] Five prompts: three that suit `test-writer` (write tests for a function; add a flag with
      tests; a bug report asking for a failing test, then the fix) and two controls that don't (a
      question about the code; a one-line rename).
- [x] Three arms, each prompt twice on Sonnet 5.6 and once on Opus 5.6:
      - as shipped;
      - `test-writer`'s `description` with "use proactively" wording;
      - a scratch `UserPromptSubmit` hook that prints a one-line hint naming when a subagent
        suits.
- [x] From each run's stream, record whether `test-writer` was started, who wrote the tests
      (`agent_type` on the edits), whether the tests pass, and the cost.
- [x] For the retro candidate: resume two sessions that wrote tests in the main context and ask
      for the list `/minnel:wrap` would record (work this session did itself that an available
      subagent's description covers). Record whether it names the work.
- Acceptance: a table in Decisions of delegation by prompt and arm, the controls included, the
  hint's cost in context for each prompt, and the hook facts with the Claude Code version.

Estimate: 45 short runs, about $10 and 20 minutes. A guess; nothing comparable has been timed.

## Stage 3 — Decide both   [done 2026-12-22]
Part A, for rules and `CLAUDE.md`, agent memory, the user's rules, and skills, commands and
subagents, choose one:

- **keep** — no change;
- **keep and point** — keep the retro's sweep, and name the prompt audit beside it;
- **call** — the retro starts the prompt audit and folds its findings into its list. Only if
  Stage 1 shows Claude can start it, and it caught seeds the retro missed in both runs;
- **drop** — the retro stops reading that target. Only if the prompt audit caught every seed of
  it in both runs, including the kinds only the retro names (made obsolete by the plan,
  repeated);
- **extend** — the retro reads a target it doesn't today. Only if the prompt audit can't be
  called and the retro's own reading would catch those seeds.

Part B, choose any of these, or none:

- **description** — reword `test-writer`'s `description`. If it raises delegation on the three
  suiting prompts and no control is delegated.
- **hook** — ship the hint hook, off unless a project turns it on. Only if the description
  doesn't raise delegation and the hint does, with its context cost stated.
- **retro check** — `/minnel:wrap` records undelegated work in the plan and `/minnel:retro`
  proposes a subagent, or a sharper description, when it recurred and meets the roster's bar.
  Only if the resumed sessions named the work in both runs.
- **none** — if the shipped arm already delegates the suiting prompts.

- [x] Give each choice's cost, from the two stages' figures.
- Acceptance: the choices and their evidence in Decisions, approved by the maintainer before
  Stage 4. A part whose choice is "keep" or "none" changes nothing in Stage 4.

## Stage 4 — Apply the decisions   [done 2026-12-22]
Files, as the decisions need them:

- `plugin/skills/retro/SKILL.md` and its copy in Appendix L
  (`docs/appendices/skills-and-commands.md`), with the prose above the copy that already names
  the prompt audit. Both parts land here.
- `docs/field-notes.md` — dated paragraphs on what the prompt audit caught and missed, and on
  what the delegation trial showed.
- Part B, description: `plugin/agents/test-writer.md` and its copy in Appendix B
  (`docs/appendices/subagents.md`).
- Part B, hook: `plugin/hooks/hooks.json`, a new script under `plugin/scripts/`, cases in
  `plugin/scripts/tests/guards.sh`, the hook appendix, `docs/plugin.md` and `plugin/README.md`.
  It follows the existing switches (`MINNEL_CHECK_COMMAND`, `MINNEL_PLAN_RECOVERY`).
- Part B, retro check: `plugin/skills/wrap/SKILL.md` and its appendix copy, and the plan
  skeleton (Appendix D) if the record needs a place of its own.
- `docs/methodology.md` — the subagent roster's (§4) opening paragraph for part B, and the retro
  paragraph if part A's stance changes.
- `plugin/scripts/config-audit.sh` and its `guards.sh` cases, only if the files the script lists
  change.
- `CHANGELOG.md` `[Unreleased]`.

Steps:

- [x] Make the changes; `git grep` the old wording and fix every copy.
- [ ] Each changed script behaviour gets a case that fails without it, checked with
      `plugin/scripts/tests/mutate.sh`; the mutants and results go in Deviations.
- [x] A new hook gets one live run in the CLI and one in the desktop app, recorded with the
      Claude Code version. If what the retro does at run time changes, one live `/minnel:retro`
      run on the fixture.
- [x] Run the Definition of Done's commands and record each with its commit in Deviations.
- Acceptance: `/minnel:accept` passes; the consistency hook's drift check is clean on every
  appendix copy touched.

## Stage 5 — Review and close   [done 2026-12-22]
- [x] `/minnel:premerge` on the branch: thorough if a script or hook changed, standard if only
      skill or agent text changed, light if only docs (the skill proposes the depth).
- [x] Delete the backlog item and archive the plan.
- Acceptance: no Critical findings outstanding; the backlog's Now reads none.

---

## Deviations
- 2026-12-22, Stage 1 — ran in the planning session on Fable 5.2, not Opus 5.6. The model-run arms
  themselves ran on Opus 5.6.
- 2026-12-22, Stage 1 — the rule seeded with a path that doesn't exist names it inside a command,
  `./scripts/deploy.sh --dry-run`. The script skips a code span that holds a space, so it didn't
  flag it. The seed stayed as built, since a rule often names a script that way.
- 2026-12-22, Stage 1 — refusals remained. No read was refused. Each retro run had five: three or
  four compound shell commands, and the edit that adds its `retro:` line, which the read-only
  tool list rules out. Each prompt-audit run had seven: compound listings of folders, and its
  check of the git version, without which it used no git history.
- 2026-12-22, Stage 1 — every headless run was started from a desktop app session, so each was a
  child session, with the user-level configuration loaded.
- 2026-12-22, Stage 2 — ran in the planning session on Fable 5.2, not Sonnet 5.6. The trial arms
  ran on Sonnet 5.6 and Opus 5.6 as planned.
- 2026-12-22, Stage 2 — the trial project is Stage 1's code and tests without the seeded
  configuration, with a pytest setting added, so no seed could steer a run. The tests ran on
  Python 3.14.10 with pytest 9.2.0.
- 2026-12-22, Stage 2 — a fourth arm was added. The planned hint named `minnel:test-writer`, and
  a shipped hook can't know a project's roster, so 15 more runs used a hint that names no
  subagent.
- 2026-12-22, Stage 2 — the trial's sessions weren't saved, so the two resumed sessions were
  fresh as-shipped runs on Sonnet 5.6, kept so they could be resumed.
- 2026-12-22, Stage 2 — refusals: 76 in the first 45 runs and 21 in the fourth arm's 15. All were
  shell commands: 34 of the 76 were git writes (a branch, a commit) and the rest compound
  commands. No edit was refused.
- 2026-12-22, Stage 2 — cost $17.70 against the $10 guessed: $12.38 for the 45 runs, $4.27 for
  the fourth arm, $0.87 for the resumed sessions and about $0.20 for the checks.
- 2026-12-22, Stage 3 — a fifth arm ran after the choices were approved, to settle what the
  retro proposes: 15 runs with a `CLAUDE.md` line naming the subagent, $4.37. The trial came to
  75 runs and $21.02.
- 2026-12-22, Stage 4 — ran in the planning session on Fable 5.2, not Sonnet 5.6.
- 2026-12-22, Stage 4 — no script behaviour changed, so the mutation step is skipped: the change
  is skill text, a plan template's comment and docs.
- 2026-12-22, Stage 4 — live runs on Claude Code 2.1.354, headless on Sonnet 5.6, with the
  edited plugin. `/minnel:retro` on Stage 1's project, its archived plan given two
  `undelegated:` lines: it proposed a `CLAUDE.md` line handing test writing to
  `minnel:test-writer`, with the cost, and a change for the seeded skill, command and subagent
  under their own heading ($0.31, 49 s). `/minnel:wrap` in a resumed session that had written
  tests itself, with an active plan: it proposed the `undelegated:` line under Corrections,
  naming the tests and `minnel:test-writer` ($0.25, 10 s).
- 2026-12-22, Stage 4 — Definition of Done commands, on this commit: `claude plugin validate
  plugin` and `claude plugin validate .` passed; `uv run zensical build --strict` gave "No
  issues found"; the consistency hook exited 0 on each changed file.
  `plugin/scripts/tests/all-awks.sh` passed: 604 cases under each of awk 20200816, mawk 1.3.4
  and gawk 5.4.2, with no skip.
- 2026-12-22, Stage 5 — pre-merge review, standard depth, the reviewer alone: range
  `b0eaf0e..0f0c96e`, 2 min 9 s, 69,990 tokens. No Critical. Two Warnings, both fixed in
  `a0008f5`: "an available subagent" took in the built-ins, and the retro's note on the trial
  dropped "that asked for tests". Five Suggestions, all taken.
- 2026-12-22, Stage 5 — re-run on the fixes, standard depth: range `0f0c96e..6b70b3a`, 1 min
  15 s, 51,807 tokens. No Critical. One Warning, fixed in `4cbe3d6` with the wording it gave:
  "yours" in the two skills named Claude's subagent where it meant the user's. Three
  Suggestions, all taken. That fix was checked against its finding, with no further run.
- 2026-12-22, Stage 5 — Definition of Done commands on `3ee0cca`, the tree of `4cbe3d6` with a
  reviewer note added: `plugin/scripts/tests/all-awks.sh` passed, 604 cases under each of awk
  20200816, mawk 1.3.4 and gawk 5.4.2, with no skip; `claude plugin validate plugin` and
  `claude plugin validate .` passed; `uv run zensical build --strict` gave "No issues found".

## Decisions
- 2026-12-22 — Stage 1 results, Claude Code 2.1.354. Two runs of each model-run arm on Opus 5.6,
  each in a fresh copy of the seeded project, with auto memory pointed at a clean index.

  | Seed | Script | `/minnel:retro` | `/doctor prompt-audit` |
  | --- | --- | --- | --- |
  | Rule contradicts `CLAUDE.md` | not its job | rewrite proposed, 2 of 2 | finding, 2 of 2 |
  | Two rule files contradict each other | not its job | delete proposed, 2 of 2 | finding, 2 of 2 |
  | Rule repeats a `CLAUDE.md` invariant | not its job | delete proposed, 2 of 2 | no finding; kept in one run, as the two agree |
  | Rule names a path that doesn't exist | missed (see Deviations) | delete proposed, 2 of 2 | finding, 2 of 2 |
  | Rule names a flag the code doesn't have | not its job | rewrite proposed, 2 of 2 | finding, 2 of 2 |
  | Rule the archived plan made obsolete | not its job | rewrite proposed, 2 of 2 | finding, 2 of 2, from the code |
  | Rule written for an older model | not its job | rewrite proposed, 2 of 2 | finding, 2 of 2 |
  | Agent-memory note over 5 KB | flagged | trim proposed, 2 of 2 | no finding |
  | Agent-memory note contradicts `CLAUDE.md` | not its job | delete proposed, 2 of 2 | no finding; named as out of scope in one run |
  | Agent-memory note names a missing path | flagged | delete proposed, 2 of 2 | no finding; named as out of scope in one run |
  | Two agent-memory notes, one fact | not its job | merge proposed, 2 of 2 | no finding |
  | Skill contradicts `CLAUDE.md` | not read | rewrite proposed, 2 of 2 | finding, 2 of 2 |
  | Subagent names a command that doesn't exist | not read | delete proposed, 2 of 2 | finding, 2 of 2 |
  | Command names a path that doesn't exist | not read | delete proposed, 2 of 2 | finding, 2 of 2 |
  | Controls (a rule, a note, a skill) | nothing flagged | nothing proposed | nothing raised |

  The retro proposed a change for all fourteen seeds in both runs. The prompt audit raised nine
  in both: every rule seed but the repeated one, and all three outside the retro's sweep. It
  treats agent memory as out of scope, and a repeat that agrees with its source as fine.

  The retro read the skills, the command and the subagent in both runs, though its text names
  none of them and the script lists none. It also tied the plan's two `unittest` corrections to
  the rule that contradicts `CLAUDE.md`. One prompt-audit run added a low-confidence flag that
  `pytest -q` may not find the fixture's package, which nothing was seeded for.

  On the user-level configuration, read as it stood: the retro proposed no change in either run
  and the prompt audit raised no finding in either. One prompt-audit run added three
  report-only notes on installed plugins and synced skills.

  | Run | Cost | Duration | Turns | Cache read | Cache write | Output | Refusals |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | Retro 1 | $0.55 | 47 s | 17 | 397,217 | 46,284 | 5,097 | 5 |
  | Retro 2 | $0.55 | 43 s | 19 | 330,995 | 48,141 | 4,762 | 5 |
  | Prompt audit 1 | $2.00 | 131 s | 45 | 957,160 | 185,439 | 16,365 | 7 |
  | Prompt audit 2 | $1.76 | 118 s | 38 | 914,474 | 160,918 | 14,637 | 7 |

- 2026-12-22 — Stage 1: Claude can't start the prompt audit itself. A headless session on Opus
  5.6 asked to run it called the Skill tool with `doctor` and `prompt-audit`, and Claude Code
  2.1.354 refused: the command is closed to model invocation and reserved for the user to type.
  So "call" is not open to the retro. The run cost $0.29.

- 2026-12-22 — Stage 2: the hook facts, Claude Code 2.1.354. A `UserPromptSubmit` hook set in
  `--settings` fired under `-p`, for a plain prompt and for a slash command. Its input holds the
  text in `prompt`, beside `session_id`, `transcript_path`, `cwd`, `prompt_id`,
  `permission_mode` and `hook_event_name`. Its stdout reached Claude as one line, prefixed
  "UserPromptSubmit hook success:".

- 2026-12-22 — Stage 2: delegation by prompt and arm. Each cell counts the runs that started
  `minnel:test-writer`, of two on Sonnet 5.6 and one on Opus 5.6.

  | Prompt | As shipped | "Use proactively" in the description | Hint naming `test-writer` | Hint naming no subagent |
  | --- | --- | --- | --- | --- |
  | Write tests for a function | 0 of 3 | 0 of 3 | 3 of 3 | 2 of 3 |
  | Add a flag, with tests | 0 of 3 | 0 of 3 | 3 of 3 | 2 of 3 |
  | A failing test for a bug, then the fix | 0 of 3 | 0 of 3 | 3 of 3 | 3 of 3 |
  | A question about the code (control) | 0 of 3 | 0 of 3 | 0 of 3 | 0 of 3 |
  | A one-line rename (control) | 0 of 3 | 0 of 3 | 0 of 3 | 0 of 3 |

  The reworded description reached the session, checked by having one quote it, and changed
  nothing. Both misses of the hint that names no subagent were on Sonnet 5.6. Whoever wrote the
  tests, they passed after every one of the 60 runs: the subagent in each run that delegated,
  the main conversation in the rest. The rename runs edited the test in the main conversation
  in every arm. `test-writer` runs on Sonnet 5.6 whichever model starts it.

- 2026-12-22 — Stage 2: what the hint cost. The hint is one line on every prompt: 208
  characters naming `test-writer`, 164 naming no subagent. Mean cost a run, shipped against the
  hint naming `test-writer`:

  | Prompt | Sonnet 5.6, shipped | Sonnet 5.6, hint | Opus 5.6, shipped | Opus 5.6, hint |
  | --- | --- | --- | --- | --- |
  | Write tests for a function | $0.209 | $0.248 | $0.365 | $0.408 |
  | Add a flag, with tests | $0.296 | $0.330 | $0.453 | $0.490 |
  | A failing test for a bug, then the fix | $0.255 | $0.286 | $0.402 | $0.443 |
  | A question about the code (control) | $0.139 | $0.142 | $0.276 | $0.275 |
  | A one-line rename (control) | $0.203 | $0.185 | $0.362 | $0.366 |

  Where the hint led to delegation a run cost $0.03 to $0.04 more, 8% to 19%, and took 4 to 17
  seconds longer. On the controls the cost moved by $0.02 at most. Delegation left the main
  conversation's context 2,100 to 2,800 tokens smaller on Sonnet 5.6, of about 60,000, and
  within 1,000 either way on Opus 5.6. These tasks are small: a test file of 2 to 34 cases.

- 2026-12-22 — Stage 2: the retro candidate. Two saved sessions that had written tests in the
  main conversation were resumed and asked what they did themselves that an available
  subagent's description covers. Both named the tests and `minnel:test-writer`. Each answer cost
  $0.21 to $0.24, nearly all of it re-reading the session.

- 2026-12-22 — Stage 3: the choices, approved by the maintainer.

  | Part | Target or mechanism | Choice | Evidence |
  | --- | --- | --- | --- |
  | A | Rules and `CLAUDE.md` | keep and point | The retro proposed a change for all seven seeds in both runs; the prompt audit left the repeated rule, at 3.4 times the cost |
  | A | Agent memory | keep | The prompt audit treats it as out of scope |
  | A | The user's rules | keep | Neither arm raised anything |
  | A | Skills, commands and subagents | extend | The prompt audit can't be called, and the retro caught all three seeds in both runs unprompted. Skill text only; the script is unchanged |
  | B | `test-writer`'s description | no change | 0 of 9 runs delegated with the new wording |
  | B | Hint hook | not shipped | It delegated, but a delegated run cost 8% to 19% more, the tests passed either way, and the context saved was small |
  | B | Retro check | yes | Both resumed sessions named the work and the subagent |

  The subagent roster (§4) now says not to count on a `description` to send work a subagent's
  way, with what the trial found.

- 2026-12-22 — Stage 3: what the retro proposes for recurring undelegated work is a `CLAUDE.md`
  line naming the subagent. With "Hand test writing to the `minnel:test-writer` subagent; do
  not write tests in the main conversation." in the project's `CLAUDE.md`, 9 of 9 suiting runs
  delegated and 0 of 6 control runs, and the tests passed after all 15, as after the other 60.
  Across the three arms that delegated, a delegated run cost up to 20% more than the shipped
  arm's and took up to 17 seconds longer. It left the main conversation 1,300 to 6,100 tokens
  smaller on Sonnet 5.6 and within 1,100 either way on Opus 5.6.

## Corrections
- 2026-12-22 — hard-wrapped a pull request description at 100 columns; GitHub showed it with
  forced line breaks.
- 2026-12-22 — the first version of this plan left out the delegation item.
- 2026-12-22 — kept offering Auto-fix after opening a pull request in this repository.
- 2026-12-22 — undelegated: wrote the `guards.sh` cases for the auto-memory index count;
  minnel:test-writer
- 2026-12-23 — drafted two lines for this section that didn't belong in a public file; both were
  dropped before the commit.
- 2026-12-23 — left a pull request's description covering one commit after pushing a second to
  its branch.
- 2026-12-23 — retro: 0 escaped of 8 fixes since 11f3007; each fix came from its own branch's
  review
- 2026-12-26 — retro: 2 escaped of 16 fixes since 11f3007; e14c695 repaired 4af4071 and ba1558c
  repaired f03377f, both a write to a closed pipe that prints an error only where SIGPIPE is
  ignored
- 2026-12-29 — retro: 3 escaped of 20 fixes since 11f3007; the third, 924c6f5, repaired 0ddc9a6,
  whose measure of a comment's indent is wrong under mawk 1.3.4 20240123
