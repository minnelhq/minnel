# Minnel: a file-first operating model for Claude Code

*A discipline for driving Claude Code, written for experienced solo developers. Last updated 2026-12-31.*

---

## Operating principle

This is an **operating model**: a file-first way of working you keep running, not a procedure you run once; "the methodology" is the shorthand used for it throughout.

The job is to engineer a repeatable environment around the model. The scarce resource is the model's **attention**. Its **context window** rarely runs out now, but every line in it takes a little of that attention and is paid for again on each request. A good methodology is therefore mostly a set of decisions about two things:

1. **What you persist to files** — so intent survives compaction (Claude Code summarising a long conversation to free context), session restarts, and your own forgetfulness.
2. **What you enforce deterministically** — so correctness does not depend on the model remembering a rule.

Everything below follows from that. The second point matters most when nothing else checks the work. Without a CI pipeline or a second reviewer, hooks and a review subagent are the checks you have. With CI, hooks move some of those checks to the moment of the edit, where the agent can still act on them.

**What Claude Code already does, and what Minnel adds.** Claude Code covers part of this itself. After a compaction it reloads from disk the project's `CLAUDE.md`, its rules without `paths` and the plan written in plan mode, where Claude researches and proposes before it edits ([what survives compaction](https://code.claude.com/docs/en/context-window#what-survives-compaction)). Its [best practices](https://code.claude.com/docs/en/best-practices) recommend much of the rest: a short `CLAUDE.md`, a check Claude can run, a reviewer with a fresh context, hooks for rules with no exceptions, and a line in `CLAUDE.md` for anything corrected twice. Where the two overlap, use what Claude Code ships; the sections below say where. Minnel adds four things:

1. **A plan file in the repository** (§3). A plan-mode plan holds what was proposed and sits under `~/.claude/plans` by default. Minnel's holds the stages with their acceptance criteria, which one is current, what changed on the way and what was decided, versioned beside the code.
2. **A Definition of Done, loaded as a rule and checked at Accept** (§8, §2). Done is a written list, and each item is reported with its evidence.
3. **Corrections recorded each session and read at a retro** (§8), with a count of the defects the review let through.
4. **Dated field notes** ([field notes](field-notes.md)). Each says what was tried, on which version and in how many runs.

**How the sections fit.** Context architecture (§1) and plans (§3) say what lives in which file. The core loop (§2) is the working rhythm. The subagent roster (§4), the model and mode matrix (§5), hooks (§6) and review and commit discipline (§7) supply its tools and checks, and skills and rituals (§10) turn its steps into one-keystroke habits. Solo product discipline (§8) and sessions and git hygiene (§9) cover the work around the code, from the backlog to parallel sessions. The trust boundary (§11) is the security stance. To watch the loop run once before reading the parts, start with [the worked example](worked-example.md).

**Where to find it.** The questions that come up mid-task, and where each is answered:

| Question | Where |
|---|---|
| What goes in `CLAUDE.md`, a rule or a doc? | Context architecture (§1) |
| Does this task need a plan? | The core loop (§2), under "Plan only when the task merits it" |
| What does a plan file hold, and where does its pointer live? | Plans (§3); the skeleton is Appendix D |
| Build a subagent, or use a built-in? | The subagent roster (§4) |
| Which model and permission mode? | The model and mode matrix (§5) |
| What can a hook enforce, and what do the guards block? | Hooks (§6); the scripts are Appendix C |
| When does the review run, and when again? | [Review before merge](#review-before-merge) (§7); the premerge skill (Appendix R) |
| What do I read myself before a merge? | [Review before merge](#review-before-merge) (§7) |
| What counts as done, and what does Accept check? | [Definition of Done and Accept](#definition-of-done-and-accept) (§8); Appendices E and K |
| How is the backlog ordered, and what goes in the changelog? | [Backlog, changelog and releases](#backlog-changelog-and-releases) (§8) |
| When do I run a retro, and what comes out of it? | [Retro](#retro) (§8); Appendix L |
| How do I end a session, or run two at once? | Sessions, concurrency and git hygiene (§9) |
| Skill, rule or subagent? Who starts a ritual? | Skills and rituals (§10) |
| What may untrusted content do? | The trust boundary (§11) |
| Which Claude Code version does a mechanic need? | The [field notes](field-notes.md) |
| How do I install, configure or remove the plugin? | The [plugin guide](plugin.md) |

**Where to start.** Taken whole, this is a lot to keep: a `CLAUDE.md` with a working agreement, a Definition of Done, plan files, a backlog, a changelog, design decisions and the reviewer's memory, with seven skills, two custom subagents, five hook scripts and a git hook beside them. Don't adopt it whole. Six pieces are the minimum, each added when the work first asks for it:

1. **A `CLAUDE.md` of one screen** (§1), on day one: the invariants and the build and test commands.
2. **One deterministic check** (§6), also on day one: the test or lint command, run by a hook after each edit.
3. **A short Definition of Done** (Appendix E), with the first change you ask Claude to call finished.
4. **A plan file** (§3), for the first task that outlasts a session, and not before.
5. **The reviewer** (§4), before the first branch reaches your main branch.
6. **The correct-twice rule** (§8), the second time you correct Claude for the same thing: change the configuration, so the correction isn't needed a third time.

Everything else waits for its own trigger. A backlog earns its place when the candidates no longer fit in your head, a ritual when you have run its steps by hand twice (§10), and `test-writer` or another subagent when you keep starting the same worker (§4). The roadmap, `/release` and the `commit-msg` hook are for a project that publishes releases (§8). With [Minnel's plugin](plugin.md) the whole set arrives at once: use these six, and leave each other piece until its trigger comes.

**Evidence and its limits.** The use behind this document is one developer's. Minnel has run on this repository, which is Markdown and shell, and on eleven of the author's other projects. The oldest took it up in June 2026, and nine of them in November or December of that year. Eight are public. Six are mainly Python: a mail backup tool ([mailcellar](https://github.com/mailcellar/mailcellar)), a comic-strip renderer ([comic-spec](https://github.com/tcrossland/comic-spec)), a trading backtest ([stat-arb-from-scratch](https://github.com/tcrossland/stat-arb-from-scratch)), a Gmail MCP server ([gmail-mcp](https://github.com/tcrossland/gmail-mcp)), an archive of Claude Code sessions ([gleanings](https://github.com/tcrossland/gleanings)) and a Claude plugin ([github-curator](https://github.com/tcrossland/github-curator)). Two are Rust: an image tracer ([kento](https://github.com/tcrossland/kento)) and a JPEG decoder ([kento-jpeg](https://github.com/tcrossland/kento-jpeg)). Most keep their plans, backlog and Definition of Done in the repository, so you can read how the method was applied. The trials cited below are small, and each says how many runs it had and on what. Nothing here compares work done with Minnel against the same work done without it.

> **Versioning note.** Claude Code's surface moves quickly and several features below are version-gated (forks, nested subagents, the `opusplan` setting, `.claude/rules/`). Confirm against your installed version with `claude --version` and the `/help` and `/hooks` menus before relying on any specific mechanic. The [field notes](field-notes.md) record the version-dependent detail, with when it was seen.

---

## 1. Context architecture: what lives where

The governing distinction is **always-loaded vs loaded-on-demand**. `CLAUDE.md` is injected into context on every turn, so it is expensive real estate. Detailed material (architecture, plans, design decisions, and conditional rules) belongs in files under `docs/` and in path-scoped `.claude/rules/`, which load only when relevant.

| Layer | File(s) | Loading | What belongs here |
|---|---|---|---|
| Global rules | `~/.claude/CLAUDE.md` (+ `~/.claude/rules/*.md`) | At launch, all projects; a user rule with `paths` loads as a `.claude/rules/` file does ([field notes](field-notes.md#user-rules-with-a-paths-list)). Neither scope overrides the other | Personal conventions: language/spelling, tone, commit style, "ask before X", default tooling. One rules file per convention (commit style, dates, private notes) is easier to share or replace than one long file |
| Project rules + invariants | `./CLAUDE.md` (+ any in parent directories, and nested `./module/CLAUDE.md`) | At launch; a nested file once Claude reads, writes or edits a file in its subdirectory | Hard constraints/invariants, build/test commands, where the active-plan pointer lives (§3), links into `docs/`. The files are concatenated, and none overrides another; parent files run from the root down, so the one nearest the working directory is read last. Keep it lean |
| Path-specific / conditional rules | `.claude/rules/*.md` | With `paths` frontmatter, when Claude reads, writes or edits a matching file; without it, at launch | With `paths`, anything that applies to *some* of the tree, not all of it. Without, a standing checklist such as the Definition of Done, which then costs the same as `CLAUDE.md` because it loads every session |
| Architecture (explanatory) | `docs/architecture.md` | On demand (linked; read when relevant) | Component breakdown, diagrams, data model, rationale: everything that is *not* a must-obey constraint |
| Design decisions | `docs/design/*.md` (architecture decision records, ADRs) | On demand | Architecturally significant, costly-to-reverse decisions and their reasoning |
| Plans (status folded in) | `docs/plans/<name>.md` | On demand, stage-granular | Detailed, multi-stage plan; its status lives in the same file (see §3) |
| Skills (procedural) | `.claude/skills/<name>/SKILL.md` | On demand (model- or `/`-invoked) | A reusable *procedure*: how to do a recurring task; the body loads only when invoked (see §10) |
| Agent / persistent memory | `.claude/agent-memory/<agent>/` for `project` scope (or the `user`/`local` equivalent set by the subagent `memory:` field) | Recalled when relevant | Durable, hard-won learnings to carry across sessions, *not* facts the repo, git history, or `CLAUDE.md` already record |
| Auto memory | `~/.claude/projects/<project>/memory/`: a `MEMORY.md` index and one note per memory ([field notes](field-notes.md#where-auto-memory-lives)) | The index's first 200 lines or 25 KB at session start; notes on demand | What Claude saves for itself: your role and preferences, your corrections, ongoing work and decisions, pointers to outside sources. Keep nothing here that the project depends on, since the folder is outside the repository |

**No automatic precedence between scopes.** Claude Code concatenates the memory files it loads, broadest first: managed policy, user, project, local ([memory docs](https://code.claude.com/docs/en/memory)). Conflicts are *not* resolved by scope: if a user rule and a project rule contradict, the model may follow either, wherever each sits in context. So keep them consistent. Where a project must override a personal default, such as tone or commit style, say so explicitly in the project file. Path-scoped `.claude/rules/` carry no precedence over `CLAUDE.md` either.

**Keep `CLAUDE.md` lean and stable.** Left alone, it accretes into a several-hundred-line dumping ground. Then you pay context tax every turn for rules that rarely fire, and a line in a long file gets lost ([best practices](https://code.claude.com/docs/en/best-practices#keep-claude-md-short)). The test: *if a rule would not apply to most turns, it does not belong in `CLAUDE.md`*. Move it to a path-scoped `.claude/rules/` file, a doc under `docs/` or a skill. [Claude Code's cost guidance](https://code.claude.com/docs/en/costs) says the same, and adds offloading processing to hooks.

**What a compaction keeps.** After a compaction Claude Code reloads the project-root `CLAUDE.md`, the rules without `paths` and auto memory from disk. A rule with `paths` and a nested `CLAUDE.md` come back only when a matching file is next touched, and an instruction given in conversation lasts only if the summary kept it ([what survives compaction](https://code.claude.com/docs/en/context-window#what-survives-compaction)). So a rule that must hold through a long session goes in one of the files that reload, which is where the invariants, the working agreement and the Definition of Done sit.

**Split the architecture document out, but not the invariants with it.** The explanatory bulk (components, diagrams, rationale) belongs in `docs/architecture.md`, referenced from `CLAUDE.md`. But a linked doc is read only if Claude opens it, while `CLAUDE.md` is always in context. So the *hard constraints*, the rules that must hold on every change, stay as a short "Invariants" block in `CLAUDE.md`: a constraint that lives only behind a link will eventually be broken. Reference the doc by path, not with an `@` import, which pulls its full content into every turn. A project with nothing to explain yet needs no such file, and its `CLAUDE.md` should carry no pointer to one. When there is something to explain, start from [the skeleton](https://github.com/minnelhq/minnel/blob/main/templates/architecture.template.md): components, data model, boundaries and rationale. `/plan` (Appendix J) reads the document for a structural task.

**Keep a Working agreement in `CLAUDE.md` or a rules file.** Beside the invariants, a project keeps a short *Working agreement*: the how-we-work rules (plan discipline, review-before-merge, verify-don't-assume) that the sections below justify. It can sit in `CLAUDE.md`, or in `.claude/rules/working-agreement.md` with no `paths` frontmatter so it loads at launch too; keep one copy. The reviewer and the Definition of Done (Appendices A and E) accept either place. Rules that hold in every repository (hygiene for worktrees, the extra checkouts git makes of one repository, and verify-before-asserting) go in `~/.claude/CLAUDE.md` or `~/.claude/rules/`; rules that name the project's commands, branches or subagents stay in the project. The canonical text is in [the template](https://github.com/minnelhq/minnel/blob/main/templates/CLAUDE.template.md), and this document explains its rules rather than reproducing them.

**Treat the memory directory like `CLAUDE.md`, not a journal.** Agent memory (the `memory:` scope, §4) earns the same discipline as every layer above: only the non-obvious, one fact per entry, and nothing the repo, git history or `CLAUDE.md` already records. A *stale* memory is worse than `CLAUDE.md` drift, because it surfaces as authoritative background you may not think to question. Prune one that a correction contradicts, and re-verify one that names a file, flag or version before acting on it. Recall also costs context, so a speculative pile of memories taxes every session that triggers them. Claude Code's [auto memory](https://code.claude.com/docs/en/memory) earns the same: its notes live in a folder outside the checkout, one per repository, and the first 200 lines or 25 KB of its `MEMORY.md` load in every session ([field notes](field-notes.md#auto-memorys-limit-and-claude-codes-own-checks) on how that is counted). No clone or collaborator gets that folder, so a fact the project depends on goes in `CLAUDE.md` or a rule. The retro prunes both kinds of memory along with the rule files (§8), and a reviewer that keeps memory prunes its own as it goes (Appendix A). Commit a reviewer's `project`-scope notes on the branch whose review wrote them: in a worktree, uncommitted notes go when the worktree does ([field notes](field-notes.md#agent-memory-in-a-worktree)).

**The tool surface is context too.** Every connected MCP server puts its tool definitions into the same context as `CLAUDE.md`, and a chatty server's schemas can rival a long instructions file. Most tools won't fire on most turns, so they shouldn't sit in context up front. Claude Code's **Tool Search** defers them by default, loading only tool *names* until Claude reaches for one ([field notes](field-notes.md#tool-search) cover its settings). Deferral shrinks the *resting* cost, not the *catalogue*: a server you never use is better disabled (`disabledMcpjsonServers`, or left unconnected) than deferred. That is also least privilege (§11): the narrowest tool surface is the cheapest context and the smallest attack surface, and `mcp__<server>__<tool>` allow/deny rules in `settings.json` narrow what a connected server can do.

**One subtlety.** The built-in **Explore** and **Plan** subagents deliberately skip your `CLAUDE.md` and git status to stay fast and cheap, as does any subagent that sets `omitClaudeMd` (§4), Minnel's reviewer among them. So a rule that *must* reach exploration ("ignore `vendor/`") has to be restated in the delegating prompt, not merely parked in `CLAUDE.md`.

---

## 2. The core loop

```mermaid
---
config:
  layout: dagre
---
flowchart TB
  subgraph before [Before you build]
    explore[Explore] --> plan[Plan] --> challenge[Challenge] --> persist[Persist plan]
    challenge -. rethink .-> plan
  end
  subgraph build [Build, stage by stage]
    execute[Execute] --> accept[Accept] --> status[Update status]
    execute -- last stage --> review[Review the final diff] --> accept
    accept -. not done .-> execute
    status -. next stage .-> execute
  end
  persist --> execute
  status -. plan end .-> retro[Retro: config changes]
```

| Stage | Mechanism |
|---|---|
| Explore | Plan mode (read-only), or let Claude delegate to the read-only **Explore** agent (§4) |
| Plan | Still in plan mode; research via the **Plan** subagent; plan presented through the exit-plan tool. Nothing is written until you approve. Codify as `/plan` (Appendix J) |
| Challenge | Adversarial pass *before* you commit to the plan: cast Claude as a sceptic ("what's this missing? why might it not be worth doing?"). The cheap synthesis of the role tension you lose solo (see §8) |
| Persist | Write the approved plan to `docs/plans/<name>.md` *before* execution (see §3) |
| Execute | Drop to an edit-capable mode on a feature branch or worktree |
| Review | Your `code-reviewer` subagent (§4) on the branch's final diff, before the last stage's Accept and the merge (§7). Start it with `/premerge` (Appendix R) |
| Accept | Deliberately check the increment against the Definition of Done (see §8) before calling it done. Codify as `/accept` (Appendix K), which Claude runs before it reports a stage done (§10). A `Stop` hook can hold the part a command checks (§6) |
| Update status | Advance the current stage and record outcome/decisions in the same plan file |

**Plan only when the task merits it.** A one-line fix does not need a plan-mode round trip; that is ceremony. Plan first when the approach isn't obvious: a refactor, an architectural choice, or anything touching an invariant you cannot afford to get wrong. Mechanically clear work across a few files doesn't need one. You can make plan mode the session default and step out of it deliberately, or use it ad hoc. **Challenge** and **Accept** scale the same way: skip them for trivial work, apply them whenever scope or quality is in question. **Review** runs once per branch, on the final diff (§7), so Accept on a branch's earlier tasks reports it as pending, and the review runs before the last task's Accept.

When a plan is finished, run a **retro** (§8). It is the one cadence worth keeping, and events set it, not the calendar.

*See [a worked example](worked-example.md) for this loop traced end to end through one real change.*

---

## 3. Plans, with status folded in

This is the highest-leverage habit and the one most people skip. Claude Code keeps part of it for you: a plan written in plan mode goes to a file, under `~/.claude/plans` unless `plansDirectory` names a folder in the project, and is reloaded after a compaction ([what survives compaction](https://code.claude.com/docs/en/context-window#what-survives-compaction)). That file holds what was proposed. Which stage is current, what changed on the way and what was decided stay in the conversation, where a compaction can summarise them away and a new session never sees them.

Each non-trivial task gets one file under `docs/plans/`: a sequence of **Stages** worked through in order. Its status lives in the same file, not a separate `STATUS.md`: the current-stage marker, step checkboxes, deviations, the decision log and the session corrections the retro reads. With one file, no status file can drift out of step with the plan.

Three things keep this working at scale:

1. **Write the plan before executing.** After plan-mode approval, Claude writes the file: goal, stages, per-stage steps with acceptance criteria, explicit out-of-scope notes.
2. **Load by stage, not whole-file.** A multi-stage plan reloaded in full every turn is its own context tax. Structure it so the active stage reads on its own, and point Claude at that stage.
3. **Keep one pointer to the active plan, in one place.** A single line names the live plan. It can sit in your backlog's Now section (the default if you keep a backlog, §8), a `docs/plans/README.md` or `CLAUDE.md`; say in `CLAUDE.md` which. If you use the plugin and the place isn't the backlog or `CLAUDE.md`, name it in the [paths file](plugin.md#a-project-with-its-own-layout) too, for the hook that names the plan at session start. With the backlog, `CLAUDE.md` holds a fixed line that never changes. Without one, `CLAUDE.md`'s "Active plan" line names the plan file, and you edit an always-loaded file each time a plan starts or ends. The pointer names the file, not the stage, which the plan's status line carries. A cold-start session then resumes the right plan rather than guessing.

Recovery from a compaction or a fresh session becomes "read the active plan, continue from the current stage", not a reconstruction from a degraded transcript. With no ticketing system, these files *are* your project memory, versioned in the repo beside the code. When a plan is done, `/wrap` moves it to `docs/plans/archive/` and clears the pointer (§9), so finished plans stay as history without crowding the active set.

A hook backs this up, so recovery doesn't depend on the model choosing to re-read the file. A `SessionStart` hook names the active plan and its `[current]` stage (Appendix D) at startup and after a compaction, and Claude Code adds that line to the context. A `PreCompact` hook can't add context, so it asks the compaction summary to keep the same facts. Without a hook, a `# Compact instructions` section in `CLAUDE.md` makes the same request ([cost guidance](https://code.claude.com/docs/en/costs#manage-context-proactively)). [Minnel's plugin](plugin.md) ships both as one script (Appendix C).

---

## 4. Subagent roster

The temptation is to build a zoo. Resist it. The built-ins already cover most delegation, and every custom subagent is another `description` Claude must reason about when deciding where to route. Build a custom subagent only when you keep spawning the same worker, with the same instructions and the same tool restrictions.

Don't count on the `description` to send work its way. In headless runs on one small Python project, with the roster's `test-writer` (below) installed, Claude wrote the tests itself in all nine runs that asked for tests, and in nine more with "Use proactively" added to the description. A `CLAUDE.md` line naming the subagent had all nine hand them over, at up to a fifth more a run ([field notes](field-notes.md#what-gets-work-delegated)). `/wrap` records the work a session kept that a subagent covers, and the retro proposes that line where it recurs (§8).

### Built-ins worth knowing

| Agent | Model | Tools | Role |
|---|---|---|---|
| Explore | Inherits (Fable may drop to Opus) | Read-only | File discovery and code search; keeps verbose output out of main context. To search on a cheaper model, [define your own `Explore`](field-notes.md#explores-model) |
| Plan | Inherits | Read-only | Codebase research during plan mode |
| general-purpose | Inherits | All | Multi-step work needing both exploration and modification |

### Custom set for a solo workflow

| Subagent | Tools | Model | Why it earns its place |
|---|---|---|---|
| `code-reviewer` | `Read, Grep, Glob, Bash`, plus the Write and Edit that `memory` turns on | `inherit` (Sonnet for a light review that `/premerge` starts), at `effort: low` | Told to report and not fix, so it doesn't "helpfully" rewrite while reviewing. Only the prompt holds it to that: `memory` lets it write its notes, and `Bash` can write any file. A light review by default, deeper when the change warrants it. When to run it: see [review before merge](#review-before-merge) (§7). On model and effort, see the note below |
| `test-writer` | `Read, Edit, Write, Bash, Grep, Glob` | `sonnet` | Runs the project's own test command and follows its existing tests. Keeps tests offline and deterministic, and reports a failure rather than weakening the assertion. Needs write access; scope it to test files with a `PreToolUse` guard if you want belt-and-braces |
| `db-reader` *(optional)* | `Bash` + `PreToolUse` validator | `haiku` | Only if you have a recurring need to run guarded read-only queries |

### Frontmatter essentials

Only `name` and `description` are required. The most common mistake is writing the markdown body as a user prompt. It is the system prompt. Beyond `tools`/`model`, the fields that matter for this methodology:

- `disallowedTools` — a denylist; often cleaner than an allowlist when you want "everything except Write/Edit".
- `permissionMode` — `default`, `acceptEdits`, `auto`, `dontAsk`, `bypassPermissions`, or `plan`.
- `memory` — `user`, `project`, or `local`; a persistent learnings directory. `project` is the sensible default so review patterns version with the repo. Setting it turns on Read, Write and Edit so the agent can keep its notes, whatever `tools` lists. With auto memory off, the field does nothing.
- `effort` — `low`, `medium`, `high`, `xhigh`, `max` (availability depends on model).
- `omitClaudeMd: true` — starts the subagent without the user, project and local `CLAUDE.md` files and their unconditional rules (Claude Code 2.1.271 or later). Managed policy files still load, and path-scoped rules load once it reads matching files. `code-reviewer` sets it and is told to read the project's `CLAUDE.md` and Definition of Done itself; at low effort it reliably reads only the Definition of Done, so put what a review must check there. In this repository a light review started with about 44% fewer tokens and caught the same breaches on two seeded commits ([field notes](field-notes.md#a-reviewer-that-skips-claudemd)).
- `isolation: worktree` — runs the subagent in an isolated copy of the repo, auto-discarded if it makes no changes. By default the copy branches from your default branch, not from the session's `HEAD`.

**Default custom agents to `model: inherit`, against common advice.** Pin a model only where the task has a clear cost/capability shape (Haiku for mechanical search, Sonnet for analysis). Pinning Opus on a reviewer that runs on every branch is a quiet money sink. For the *sole* reviewer, `inherit` also keeps a standard or thorough review exactly as capable as whatever produced the diff, so your one gate never falls *below* the generator there. A light review is the exception: `/premerge` (Appendix R) passes `sonnet` for one, since Sonnet 5.5 found every Warning that Opus 5.5 had when three of this repository's light reviews were run again on it, and a model your working agreement names wins over both. But `inherit` can't rise *above* a cheap generator, and a same-model reviewer shares the author's blind spots. So pin a stronger or different model (or have Claude pass a `model` alias when it starts the reviewer, as the template's optional review line does) when you want the review to exceed or diverge from the generator, as on a high-risk diff written on a cheaper model.

**Effort is set the other way.** The reviewer pins `effort: low`, below most sessions, so a light review of prose, config, docs or a release cut stays cheap. Have Claude pass `effort: medium` for an ordinary code change, and `effort: high` with a request for a thorough review when the diff touches a hook, guard or script, security or data handling, or an invariant, or is large. [Field notes](field-notes.md#a-subagents-model-and-effort) give the Claude Code version that passing effort needs, and the environment variable that overrides both. The reviewer opens its report by saying whether the change needed more depth than the run gave it. Claude tells you the depth and a rough time before a review, and the review's duration and tokens after it.

See Appendix A and B for drop-in definitions.

---

## 5. Model / mode decision matrix

The table names models by alias; [field notes](field-notes.md#aliases-and-ids) list the current aliases, effort levels and permission modes.

| Task | Model | Effort | Permission mode | Plan first? |
|---|---|---|---|---|
| Architecture / data-model design | `opus` | high–xhigh | `plan` | Yes |
| Gnarly debugging, root-cause hunt | `opus` | high | `plan` → `default` | Usually |
| Default feature work (the workhorse) | `sonnet` | medium | `default`, or `acceptEdits` on a branch | Only for a refactor or unclear approach |
| Mechanical refactor in a known area | `sonnet` | medium | `acceptEdits` (branch/worktree) | No |
| Codebase exploration / search | `haiku`, set in your own `Explore` (§4) | low | `plan` (read-only) | n/a |
| Test writing | `sonnet` | medium | `default` | No |
| Docs / comments / renames | `haiku` | low | `acceptEdits` | No |

**The mode you start in.** An interactive session in the terminal or VS Code starts in `auto`, not `default` ([field notes](field-notes.md#the-starting-permission-mode)). In `auto` a classifier model reviews each action in your place and blocks what it judges risky, and edits in the working directory run without a prompt. The table's `default` is Manual mode, where Claude asks before each edit and command: choose it with `Shift+Tab` or `--permission-mode default` when a row names it. Where you stay in `auto`, no person reads the commands as they run, so the guards (§6) and your own read before a merge (§7) carry more of the weight. A guard that asks still asks you there: a hook's ask goes to you, not to the classifier, so the git guard's prompt before a push holds in `auto` ([field notes](field-notes.md#the-starting-permission-mode)).

**Two opinions.**

- Set the **`opusplan`** model option as your default. It spends the expensive model where reasoning pays off (planning) and the workhorse on execution, with no manual switching: close to the right policy for a cost-conscious solo developer.
- **Avoid `bypassPermissions` as a habit.** It skips prompts and will happily write to protected paths (`.git`, `.claude`, and so on). Claude Code's docs keep it for isolated containers and VMs ([permission modes](https://code.claude.com/docs/en/permission-modes)). Use `acceptEdits` on a feature branch or in a worktree instead: you get flow without the foot-gun, and a bad run is one `git restore` (or one checkpoint rewind) away. The trust boundary (§11) gives the fuller stance.

---

## 6. Hooks: checks at the moment of the edit

Hooks are where determinism lives inside the session. The model can forget; an exit-code-2 hook cannot. A hook that fails to run is another matter: when one crashes or times out, Claude Code still carries out the action unless the hook sets `onFailure: "block"`, and Minnel's guards let a call through when `jq` is missing ([field notes](field-notes.md#a-hook-that-fails)). Without a pipeline, they are your only automatic gate. With one, they catch some of the same failures earlier, and CI stays the authority: it runs on every push, including changes made outside Claude Code or in a session without the hooks. Three tiers:

- **`PreToolUse` guards** — the hook reads the tool input as JSON on stdin and exits `2` to block, feeding its stderr back to Claude. For a step you want to approve rather than forbid, it can instead return a `permissionDecision` of `"ask"`, and you get a permission prompt showing its reason ([hooks docs](https://code.claude.com/docs/en/hooks)). Natural matchers: `Bash` (block destructive commands, enforce read-only SQL) and `Edit|Write` (protect paths outside the working area). Catching the slips that matter is what makes `acceptEdits` reasonable. A guard that reads a command as text is a tripwire, not a sandbox: it stops an agent's slip, not a command built to get past it.
- **`PostToolUse`** — matcher `Edit|Write`: run formatter/linter, and a quick build or targeted test. Catches breakage at the moment of edit rather than three steps later. Minnel's check hook (Appendix C) runs a command the project names and shows Claude a failure beside the edit. A hook can run with `async` so it doesn't block the turn, but its output then arrives a turn later, so run a check that reports to Claude synchronously, and keep it quick.
- **Session/lifecycle hooks** — `SessionStart` for environment setup, and to name the active plan and its stage after a compaction (§3); `PreCompact` to ask the compaction summary to keep them, since its output can't add context; `SubagentStop` if you want an audit log of delegated work.

One tool call meets the first two tiers in turn:

```mermaid
---
config:
  layout: dagre
---
flowchart TB
  call[Tool call] --> guard{{PreToolUse guard}}
  guard -- exit 2 --> blocked[Blocked, reason to Claude]
  guard -- ask --> you{{You}}
  guard -- no decision --> perms{{Permissions}}
  perms -- denied --> blocked
  perms -- prompt --> you
  perms -- allowed --> run[Tool runs]
  you -- deny --> blocked
  you -- allow --> run
  run --> check[PostToolUse check] --> result[Result to Claude]
```

**A `Stop` hook is the deterministic half of Accept.** It runs when Claude finishes responding. One that exits `2` while the test command fails keeps Claude from stopping and gives it the hook's stderr, so the turn can't end on a red check ([hooks docs](https://code.claude.com/docs/en/hooks)). It holds what a command can check, and `/accept` (§2) covers the rest of the Definition of Done. It runs at the end of every turn, so keep the command quick. Claude Code overrides a `Stop` hook that blocks eight times in a row with no tool call between, and the input's `stop_hook_active` tells the script it has already sent Claude back ([hooks guide](https://code.claude.com/docs/en/hooks-guide)). It doesn't fire when you interrupt. Minnel's plugin ships none.

Hooks can also be scoped *inside* a subagent's frontmatter (they fire only while that agent runs and are cleaned up afterwards). This is the clean way to keep `test-writer`'s `Write` and `Edit` calls to test files, whatever it is asked. Its guard allows a file in a test directory (`test/`, `tests/`, `__tests__/`, `spec/`, `specs/`, or one whose name ends in `Tests`) and, for projects that keep tests beside the source, a file named as a test in Go, Python, JavaScript or TypeScript, such as `a_test.go`, `test_a.py` or `a.test.ts`. A file it writes through `Bash` isn't covered. Use the `$CLAUDE_PROJECT_DIR` prefix for hook script paths so they resolve regardless of working directory, and quote it (`"$CLAUDE_PROJECT_DIR"/.claude/hooks/bash-guard.sh`) so a project path with a space still runs. In a worktree session that the desktop app starts, or one that enters a worktree part-way through, Claude Code runs the main checkout's copy of each project hook, so a hook changed on a branch runs its old version until the main checkout has the change ([field notes](field-notes.md#hooks-in-a-worktree)). See Appendices B and C.

A Claude Code hook sees only Claude's tool calls. A convention that people follow too, such as the commit style, needs a git hook as well, because git runs it on each `git commit` in a clone where it is installed, whoever runs it. Appendix Q is a `commit-msg` hook that checks the subject against the commit style and, unless the project turns the check off, that a `feat` or `fix` commit adds its changelog line (§8). It is a tripwire like the guards: `git commit --no-verify` skips it, and CI stays the check nobody skips. The bash guard (Appendix C) blocks Claude from using `--no-verify`. A `/ship` or `/steward` watch skips the hook too: on the turns Claude takes without a message from you, Claude Code runs git with hooks turned off ([docs](https://code.claude.com/docs/en/ship-command)).

---

## 7. Review and commit discipline

A few things that matter more when few people, or none, check your work:

- **One concern per branch or worktree.** `isolation: worktree` gives a subagent an isolated checkout that is auto-discarded if it makes no changes. Use it to try an approach without polluting your working tree. By default the checkout branches from your default branch, not from the session's `HEAD` ([sub-agents docs](https://code.claude.com/docs/en/sub-agents)), so it doesn't hold work that is only on your feature branch.
- **Commit at every green checkpoint.** The `PostToolUse` check (§6) says when it passes again after a failure. Your undo granularity is your safety net: rewind covers in-session mistakes, and commits cover the rest (§9).
- **Treat `CLAUDE.md` and the memory directory as a living spec, not an archive.** A contradicted instruction is worse than a missing one. Prune as context architecture (§1) says; the retro proposes the prunings (§8).
- **Give Claude something to verify against.** A failing test, a type checker, a build command in `CLAUDE.md`. Verification loops are what turn "looks right" into "is right".

### Review before merge

**Run the review subagent on every branch that isn't trivial.** Without a PR reviewer it is your only second reader. With one, it runs first, so the person reads a diff already checked against the project's invariants and Definition of Done.

**Once, on the final diff.** Run it on the branch's final diff before every merge to your main branch, except on branches your working agreement names as trivial in advance, such as typo fixes in prose. If you commit straight to your main branch, the push is your merge: run the review on the commits you haven't pushed, naming that range to `/premerge`, and push after it. Running it after every edit costs more and reads nothing the last run won't, since the final diff holds every edit. The premerge skill (Appendix R) says when to re-run the review and what to check yourself after its last run, and the Definition of Done (Appendix E) has you record the checks you ran, so the reviewer cites them rather than run them again.

**Nothing unread should merge by itself after that run.** GitHub's auto-merge (the desktop app's "Merge when ready") merges once the required checks pass, so a commit pushed after the review by something that works without you, such as Claude Code's Auto-fix or a `/ship` or `/steward` watch, goes in unread. Keep auto-merge off while anything of that kind can push to the pull request; [Claude Code's docs](https://code.claude.com/docs/en/ship-command) say the same of a watch.

**Check the review ran, and read part of the diff yourself.** Nothing enforces the review: it is a rule in your working agreement, so it depends on the model following it, and no hook stops a merge without one. `/premerge` leaves a dated `review:` line in the plan, or gives you one for the pull request's description (Appendix R). Check that its range ends at the head commit before you merge. The reviewer also misses things, and it usually runs on the model that wrote the change, so it shares the author's blind spots (§4). In this repository's retros, 12 of 51 `fix` commits repaired a defect that had already merged ([field notes](field-notes.md#what-the-review-lets-through)). So read the review's findings and what became of each, then the list of changed files against the plan's stage. Read in full what a thorough review is for: a change to an invariant, to a hook, guard or script, or to security or data handling. Read the tests' assertions too, since a passing test shows only what it asserts.

---

## 8. Solo product discipline

The product-owner and scrum-master roles don't vanish when you work alone; they relocate. The test for any scrum activity: does it coordinate *multiple humans* (drop it) or *manage scope, uncertainty and quality* (keep it)? Product-owner work becomes persisted decision artefacts. Scrum-master work becomes tuning your human-agent operating system, and the "team" whose blockers you clear is partly **Claude**.

Four things are worth folding in. Everything else (standups on a cadence, story points, velocity, burndown) is coordination machinery you no longer need, and re-adding it as solo ritual is negative-value busywork.

Those four add little to keep: two files (`docs/backlog.md` and a root `CHANGELOG.md`), one rules file (the Definition of Done), and two habits the core loop (§2) already has, Challenge and the retro. That counts this section only. [Where to start](#operating-principle) counts the whole methodology and names the six pieces to begin with. Anything heavier rebuilds the ceremony you were right to leave behind.

### Definition of Done and Accept

**The highest-value import, and it matters *more* with an agent.** Claude declares victory the instant something builds unless the bar is pinned down. Keep a project-wide DoD in `.claude/rules/` (Appendix E) and per-stage acceptance criteria in the plan file, so the **Accept** stage checks against an explicit list rather than a vibe. Before a stage or a non-trivial change is called done, Accept reports each item with the command or evidence that confirms it, as PASS or FAIL; an item due only before merge, such as the review, is pending until then (Appendix K). Nothing checks that Accept ran or that its list was complete, and the [worked example](worked-example.md#accept-prompted-by-a-hook-and-incomplete) has one that wasn't. So read the list when it matters, and put what a command can check behind a `Stop` hook (§6).

### Backlog, changelog and releases

**A backlog as a persisted, ordered file.** The value is the externalised queue, not the ceremony: priorities out of your head, and a place to point the agent at "the next thing". Keep `docs/backlog.md` (Appendix F): each item tagged type/value/effort with a one-line *why now*. Keep the prioritisation *thinking*; drop the estimation theatre.

**Add the release pieces only if you publish releases.** The release headings under Next, the roadmap `/triage` shows, `/release`, tags and the `commit-msg` hook (Appendix Q) serve a project whose versions other people install. A project only you run can stop at an ordered backlog, with a changelog if you want the record.

**Order the backlog Now, Next, Later, and promise releases only for Next.** The sections follow the Now–Next–Later roadmap [Janna Bastow devised at ProdPad](https://www.prodpad.com/blog/invented-now-next-later-roadmap/). Now is the active plan. Next is ordered and expected, and may group its items under a heading for the release they are meant for (Appendix F). Later is deliberately undated, because the far end of a backlog can't keep promises. Grouped that way, the backlog is the roadmap anyone reading the repository sees, and the only record of which release each item is meant for. `/triage` (Appendix P) keeps it current: it flags items that have shipped or gone stale, drafts a new order and grouping for Next, and shows the roadmap. `/release` (Appendix M) checks the items still under the version being cut.

**Backlog, plan, and changelog are one lifecycle.** The same unit of work moves through three views: a backlog item (a candidate: *what might happen*), pulled into a plan (committed: *what's happening*, §3), and on completion recorded in the changelog (shipped: *what happened*, user-facing). Tag backlog items by type (`feat`/`fix`/`debt`/`chore`) so they pre-sort into changelog categories; when an item ships, its user-facing outcome lands in the changelog and the backlog line is removed. Future, present and past work then each have a record.

**The changelog is a curated human artefact, not a generated one.** Name its format, and the commit style its entries are drafted from, in your conventions (§1); the default is Keep a Changelog with SemVer and ISO dates (Appendix H). Keep `CHANGELOG.md` at the repo root, the one deliberate exception to the `docs/` rule, because tools and readers expect it there. Don't auto-generate it from `git log`: `/release` (Appendix M) drafts Unreleased entries from the finished plan and its commits, and you curate them. The `commit-msg` hook (Appendix Q) can make each `feat` or `fix` commit carry its own line, so nothing waits for the release. Keep it distinct from its neighbours: the changelog says *what changed, user-facing*; the plan's decision log says *why, internally*; an ADR says *which architectural choice, and its consequences*. The rule of thumb: if a user or installer would care, it's a changelog line; if only a future maintainer would, it isn't.

**Close a release with a tag, and a published release where the host has them.** Tag the commit that put the release on the main branch once CI has passed on it; the next `/release` reads the commits since that tag. Where the host publishes releases, publish one from the tag with the version's changelog section as its notes, so people watching the repository hear of it. Both change shared state, so they have one owner who confirms them with the user (§9). Run `/release <version>` again once the release is merged and it proposes both (Appendix M).

### Retro

**The retro is the one ceremony that pays for itself, because here the process *is* the product you're tuning.** Every time you correct Claude twice for the same thing, that's a defect ticket against your configuration. `/wrap` records each session's corrections in the plan, so the retro (Appendix L) reads the whole plan's. `/wrap` also records the work a session did itself that a custom subagent covers. Where that recurs, the retro proposes a `CLAUDE.md` line that hands it over, as the subagent roster (§4) explains. `/premerge` (Appendix R) records each review finding in the plan too. A kind of finding that recurs is a correction that recurs, so the retro proposes a fix for it, and proposes amending, merging or deleting the reviewer's notes. The retro also counts escaped defects: `fix` commits that repair work already on the main branch before their own branch began, counted up to the next plan so each fix counts once. That number is a rough measure of what the review gate lets through, and the retro records it in the plan as a dated `retro:` line. The output is concrete: a `CLAUDE.md` line, a `.claude/rules/` entry, a hook, a subagent. Configuration that only grows turns into the dumping ground that context architecture (§1) warns about, so the retro also prunes. It proposes deleting, merging or rewriting the rules, memories, skills, commands and subagents the finished plan made obsolete, those that repeat each other or the Definition of Done, those naming what no longer holds, and those that contradict another scope (§1). Claude Code's `/doctor prompt-audit` covers part of the pruning: it flags instructions written for older models, references to files that no longer exist and files that contradict each other. Only you can start it, so run it beside the retro (Appendix L; [field notes](field-notes.md#the-prompt-audit-beside-the-retros-sweep) compare the two). Run the retro at plan boundaries, not on a calendar.

### Impediments and the lost role tension

**Impediment removal becomes context engineering, and the lost role tension can be bought back.** An agent's blockers are removable: missing context (→ the plan, an architecture doc, a `CLAUDE.md` gap), missing tools (→ an MCP server or permission rule), ambiguous spec (→ tighter acceptance criteria). The genuine *loss* solo is independence: you're both judge and advocate. That's when the magpie problem bites, the interesting refactor over the valuable feature. Buy the missing seat back by casting Claude as sceptic at the **Challenge** stage: "argue this isn't worth building", "find the holes in these criteria".

---

## 9. Sessions, concurrency and git hygiene

One rule prevents most of the trouble: **one session, one worktree**. Never run two sessions in the same working directory. Git's working tree and index are shared mutable state, so two Claude sessions (or a session and you) in one checkout race on that state. One overwrites the other's edits, a session reads a file the other is mid-changing, or an over-eager `git add -A` sweeps up another session's half-written work.

Isolate with git worktrees. Neither the CLI nor the desktop app creates one by default, which is where people get caught, so check where a session is rather than assume: `pwd` in that session shows its checkout ([field notes](field-notes.md#worktree-defaults) say how to start one). For subagents, `isolation: worktree` gives the same per-dispatch guarantee. Add `.claude/worktrees/` to `.gitignore` so worktrees don't show up as untracked files in your main checkout.

Gitignored files (your `.env`, your local notes) won't exist in a fresh worktree until you copy them in. A `.worktreeinclude` at the repository root lists them, and Claude Code copies them once, when it creates the worktree. Make lasting edits in the main checkout: removing a worktree discards its copies. [Field notes](field-notes.md#copying-gitignored-files) cover a folder that is a repository of its own, and keeping the list private.

Two boundary rules stop parallel work turning into merge conflicts. Scope worktrees by module, not by task, so two sessions cannot edit the same file. And rebase between them rather than merge. Tasks in the same module share one worktree sequentially; only cross-module work goes parallel.

**If sessions already share a checkout,** stop before anything is committed: `git status` shows changes you did not make. Do not commit, switch branches or stage in a checkout another session is using. Move one session's work into a worktree of its own, comparing the copies before you discard the originals ([field notes](field-notes.md#moving-work-out-of-a-shared-checkout) give the steps).

**One owner for shared state.** Pushes, force-pushes, tags and releases change state that other sessions and open pull requests depend on. Give each one a single owner, and have that owner confirm the step with the user in their own session before running it. Check the remote (`git ls-remote origin`) before reporting whether a push happened.

Two safeguards, both reusing machinery already in the methodology:

- A **`git` `PreToolUse` guard** (§6, Appendix C) that blocks blanket staging (`git add -A`, `git add .`, `git add -u`) and `git commit -a`, and asks you to approve each `git push`. It lets an explicit `git commit` through, since a commit stays local until it is pushed and you commit at every green checkpoint (§7). A project can set staging, commits and pushes each to allow, ask or block (see the [plugin guide](plugin.md#settings)). Pair it with `.gitignore` discipline and `/security-review` (§11).
- **Real commits, not checkpoints, as the source of truth.** Claude's rewind/checkpoints don't track a file that only Bash commands changed, and a restore can discard what you or another session did since to a file Claude edited ([docs](https://code.claude.com/docs/en/checkpointing)). They aren't a version-control replacement, so in any concurrent setup they will desync. Commit at each green checkpoint and treat rewind as in-session only.

**Session close-out.** A session is ephemeral scratch; the files are the source of truth (§3). So the end-of-session ritual, `/wrap` (Appendix N), first makes sure the files are current: plan status advanced, user-facing changes drafted into the changelog's Unreleased section, decisions logged. When the plan's last stage has passed the Definition of Done (bar items pending until merge), it closes the plan: status set to done, pointer cleared, file archived. It records the session's corrections in the plan, and the work the session did itself that a subagent covers, without proposing fixes, for the retro to read (§8). For unfinished work that nothing records yet, it offers a line in the plan or the backlog. Then it ends with three lines: a suggested session name, a *pointer* to which artefacts were touched and where things landed, and what is left open, each item with the file, issue or branch that holds it, and any uncommitted changes with their state. Before you close the session, give an item marked "not recorded" a home, and commit or discard the uncommitted changes. Keep the lines pointer-shaped: a verbose summary becomes a fourth record that duplicates the plan, changelog and decision log, and a record that drifts is worse than none.

Name a session after the work it did, in a short plain phrase: one stage of `docs/plans/add-importer.md` might be "Importer retry on timeout". A plan often takes several sessions, and naming each after the plan would give them all the same name. The `Landed` line gives the plan's path, so you can still get from the session to its plan. Put the date first ("2026-06-18 Importer retry on timeout") if you want archived sessions to sort chronologically. The test is that the name is reconstructable from the work. Name and archive only sessions worth finding again; for a five-minute fix, skip it.

`/wrap` deliberately does not depend on the native session recap, which is one line about the session and never appears in a non-interactive run ([field notes](field-notes.md#session-recap)). A skill of your own works wherever skills run.

---

## 10. Skills and rituals

One more primitive completes the picture, in two uses: a skill extends what Claude *can do*, and a skill you start by name turns a ritual into a one-keystroke habit.

**Skills are the third leg of the context model.** `CLAUDE.md` is always-loaded and declarative (*what is true*); a path-scoped `.claude/rules/` file is conditional (*what applies here*); a **skill** is on-demand and procedural (*how to do a recurring task*). A skill is a `SKILL.md` under `.claude/skills/<name>/` whose body loads only when invoked: a long playbook costs nothing until it's needed. Claude invokes a skill when its `description` matches the task, or you call it explicitly. The natural candidates are the procedures you'd otherwise re-explain every time: "add a data importer", "handle a Spanish-locale date sample", "run the release checklist", "add a SwiftData migration". Skills can pre-approve their own tools and run inside a subagent (`context: fork`), so a heavy procedure executes without polluting your main context; set `disable-model-invocation` if you want a skill that only ever runs when you ask for it by name. Appendix I is an example.

This is the cleanest home for the institutional knowledge that currently lives only in your head. The test is the same as everywhere else: write a skill once you've performed the procedure by hand twice, not before. A speculative library of skills is the same over-engineering trap as a zoo of subagents.

**Rituals as skills make the methodology's discipline muscle memory.** Right now the loop depends on you remembering to follow it. A skill is also a saved prompt: you invoke `.claude/skills/<name>/SKILL.md` as `/<name>`, and it can take arguments (`$ARGUMENTS`), run shell commands and reference files. Codify the rituals as skills. One keystroke instead of a remembered intention is the difference between a methodology you follow and one you mean to.

The six rituals, with the review skill beside them, map onto the loop (§2) and the session lifecycle (§9), and run in this order:

| Skill | Run when | Where in the rhythm | Drop-in |
|---|---|---|---|
| `/plan` | starting a non-trivial task | before execution: Explore → Plan → Challenge | Appendix J |
| `/accept` | an increment looks finished; Claude runs it too | the Accept gate, before anyone calls it done | Appendix K |
| `/premerge` | a branch's last stage is built; Claude runs it too | the review, before that stage's Accept and the merge | Appendix R |
| `/wrap` | closing the session, and with it a finished plan | session end | Appendix N |
| `/retro` | a plan has finished, or the same correction has recurred | at a plan or phase boundary | Appendix L |
| `/triage` | Next no longer matches what you'd pick up | between plans, and before a release | Appendix P |
| `/release` | cutting a version, and again once the release merges | event-driven, off the per-task loop | Appendix M |

Skip any of them for trivial work: the rituals codify the discipline but do not mandate it.

**Who drives a skill.** You start a skill by typing its name, and by default Claude can also start it when its description matches the task. The test for who drives is side effects and timing. Set `disable-model-invocation: true` on a ritual that writes, commits or publishes, or that you run at a moment of your choosing (plan, retro, wrap, triage, release), so it runs only when you call it by name. Leave it off for a check that only reports and whose due point the plan shows: Claude runs accept before it reports a stage done. Leave it off too for a skill whose only write is its own record and that the working agreement asks Claude to run, as `/minnel:premerge` does before a merge. Leave it off too for *Claude's* capabilities (the importer, the migration). This repository's plugin, Minnel, ships its six rituals as skills, such as `/minnel:plan`, and sets the key on all but `/minnel:accept`.

Claude Code has merged custom commands into skills. A file in `.claude/commands/` is the [older format and still works](https://code.claude.com/docs/en/skills), with the same frontmatter as a skill except `name` and `paths`, so the same key decides who drives it. A ritual you copied there from an earlier version of this document keeps working. Move it to `.claude/skills/<name>/SKILL.md` when you next edit it: a skill can also carry supporting files.

**A skill is not a subagent.** Unless it sets `context: fork`, a skill is a prompt that runs in your *current* context, and it does not hand work to a subagent unless its body explicitly delegates (via the Agent tool, an `@agent` mention, or `subagent_type`). So Claude Code's bundled `/code-review` skill (alias `/review`) does not dispatch your `code-reviewer` subagent (§4), even where it runs a reviewer of its own, and doesn't satisfy the working agreement's review-before-merge rule. For a skill to *trigger* the reviewer, its body must delegate explicitly, as `/premerge` (Appendix R) does. `/accept` only gates on it: it checks a Definition of Done that requires the subagent run before merge.

Packaging all of this (agents, hooks, skills) into a single reusable, distributable unit is what a Claude Code plugin does. Anthropic's [Create a plugin](https://code.claude.com/docs/en/plugins/create) covers the mechanics, including [converting an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup), and its [example plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/example-plugin) is a small one to copy. Rules are the exception: a plugin can't carry `.claude/rules/`, so it ships them as a skill that writes them into the project ([field notes](field-notes.md#a-plugin-cannot-ship-rules)). Minnel's own plugin is the worked case: the [appendix index](appendices/README.md#what-the-plugin-ships) maps each artefact to the component that ships it.

---

## 11. Security: the trust boundary

A distributed, agentic harness executes code and pulls external content into its context, so it carries a real attack surface, and once you hand it to other people you will be asked for your security stance. The answer is least privilege, determinism and a human at the irreversible boundaries: the habits the rest of this methodology already runs, turned to face the threat. This section ties them together, and draws the line between what the harness does for you and what is yours to add.

**Secret hygiene.** Secrets never live in tracked files, in `CLAUDE.md`, or in anything pasted into context; keys belong in the environment, the OS keychain, or a secret manager, not in a prompt. `.gitignore` discipline and the gitignored local-notes convention keep private material out of the repo; the git guard (§9) catches a stray file swept into a commit, and asks before a push; `/security-review` checks a branch's changes for vulnerabilities such as data exposure; and the `code-reviewer` (Appendix A) checks each branch's diff and commit messages for secrets and personal data. Claude Code keeps its *own* credentials in the macOS Keychain, or in a file under `~/.claude` on Linux and Windows, but nothing stops you writing a secret into `CLAUDE.md`, so that rule is yours to hold.

**Least privilege.** Give each agent the narrowest capability that does the job. A subagent's `tools` list is a ceiling (§4), and the model and mode matrix (§5) keeps `bypassPermissions` out of daily use. Allow/deny permission rules in `settings.json` (deny wins) narrow `Bash`, `Read`, `Write` and `WebFetch` further. Beneath all of it, Bash sandboxing (OS-level filesystem and network isolation; Seatbelt on macOS, bubblewrap on Linux) is defence-in-depth where it is in force: it confines what a shell command can touch *even if a prompt injection has already defeated Claude's judgement*. Permissions stop Claude from *choosing* a dangerous action; the sandbox stops the action from *reaching* what it shouldn't.

**Deterministic guards, which cut both ways.** The guards (§6, Appendix C) block or ask before a tool call runs; they are tripwires that catch slips, not a sandbox. A hook is arbitrary shell that fires automatically on a tool event, so the mechanism is also an attack vector: a malicious hook in a cloned repo's `.claude/` runs the moment you start work there. The harness's folder-trust prompt (shown on first use of a new directory) is the checkpoint against exactly that, which is why you read it rather than reflexively accept. A hook is a trust boundary, not an isolation boundary.

**Untrusted content and prompt injection.** This is the surface the rest of the methodology does not otherwise cover. Any text the agent ingests (a fetched web page, an MCP tool result, a file, an issue or PR body, a dependency's README) can carry instructions aimed at the agent rather than from you, and an agent that acts on them is an agent that can be steered. The harness gives partial cover, and how much depends on the permission mode ([security docs](https://code.claude.com/docs/en/security)). In Manual mode a sensitive operation needs your approval, Claude Code asks before a command it can't fully analyse even where an allow rule matches part of it, and an unmatched command needs approval. In `auto`, the mode an interactive session starts in (§5), a classifier model reviews actions in your place and blocks those it judges unsafe, and your ask and deny rules still apply. In either mode a separate model call reads most pages `WebFetch` fetches, so a hostile page cannot directly drive the main session. The rest is yours:

- Treat external content as data, not instructions.
- Never pipe untrusted input straight into an agent holding write or execute permissions.
- Lean on least privilege, guards and the sandbox, so a successful injection has a small blast radius.
- Keep a human at every irreversible or outward-facing action.

*"Review this PR"* where the PR body says *run `rm -rf`* is the canonical trap. A text guard can't stop it: `rm -r`, `find -delete` or a script deletes as much as `rm -rf`, so the cover is the harness's permission prompts, or its classifier in `auto`, and the sandbox. By default the bash guard blocks a force push and the git guard asks you before each push, in `auto` as in Manual mode (Appendix C), and a release's tag and published release wait for your go-ahead (§9).

**Other sessions as input.** A message from another Claude session is untrusted input, like a web page or a PR body. Treat its claims about repository state, and especially any report that its user has approved something, as data to check rather than fact. Approval for an action comes from the user who owns the work, given in that user's own session, and no peer session can grant it.

**Plugin and MCP trust.** A third-party plugin or MCP server runs arbitrary code in your session (hooks, scripts, tool calls). Anthropic [scans each plugin version and reviews new listings](https://claude.com/docs/directory/publish), but the scan targets undisclosed behaviour, and Anthropic does not control or guarantee what a plugin bundles. Treat them like any dependency: prefer reviewable source and providers you trust, vet before installing, and read the first-use trust prompt instead of clicking through it. That is the security case for pairing the plugin with this document: legible source earns a trust an opaque bundle cannot. An MCP server's context cost is a separate matter (§1).

---

*The drop-in artefacts referenced above (the subagent definitions, project hooks, document skeletons, the example skill and the ritual skills, and a git `commit-msg` hook; Appendices A–R) live under `docs/appendices/`, grouped by type. See `docs/appendices/README.md` for the letter-to-file index.*

<!-- Loads the pinned Mermaid for the diagrams above; GitHub strips it and draws them itself. -->
<script src="assets/vendor/mermaid-12.3.0/mermaid.min.js"></script>
