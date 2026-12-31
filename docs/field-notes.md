# Field notes

*Claude Code detail behind the methodology's guidance, each note dated and, where it was observed rather than read in the docs, with the version. Last updated 2026-12-31.*

The [methodology](methodology.md) states the practice. These notes hold the detail that changes with Claude Code's version, and the step-by-step procedures the methodology points to. The Plugins section, and the review-trial note under Models, do the same for the [plugin guide](plugin.md). Claude Code moves quickly, so check a note against your installed version (`claude --version`) and the [Claude Code docs](https://code.claude.com/docs/en/overview) before relying on it.

## Context and memory

These support context architecture (§1).

### User rules with a paths list

Observed on v2.1.273 (2026-11-23). A user rule in `~/.claude/rules/` with `paths` frontmatter loads as a project `.claude/rules/` file does: when Claude reads, writes or edits a matching file. One without `paths` loads at launch. User rules load before the project's `.claude/rules/`, and neither overrides the other.

### Tool Search

Recorded 2026-06-20, updated 2026-12-21, from the [MCP docs](https://code.claude.com/docs/en/mcp). Tool Search is on by default: it defers each MCP server's full schemas and loads only tool names until Claude reaches for one. Tune it with `ENABLE_TOOL_SEARCH`. `auto:N` defers only once the combined tool definitions across all servers would exceed N% of the window, and `false` turns deferral off. To load one server eagerly again, set `alwaysLoad: true` on it in `.mcp.json`. Deferral works on Opus 4, Sonnet 4, Haiku 4.5 and later models (on Google Cloud's Agent Platform, from Opus 4.5 and Sonnet 4.5). Earlier models load everything, as do Microsoft Foundry deployments hosted on Azure.

### Where auto memory lives

Recorded 2026-12-23, from the [memory docs](https://code.claude.com/docs/en/memory#storage-location) and sessions on v2.1.354. Claude Code keeps a project's auto memory in `~/.claude/projects/<project>/memory/`: a `MEMORY.md` index and one file per memory. `<project>` comes from the git repository, so its worktrees and subfolders share one folder. A desktop-app session in a worktree read and wrote the main checkout's folder. Outside a repository, the project root names it.

`autoMemoryDirectory` moves the folder, from any settings scope; its value must be an absolute path or start with `~/`. A headless run given it through `--settings` used the folder it named. `/memory` lists the files and opens them. Claude Code's clean-up of old session transcripts skips the folder, so a note stays until you or Claude delete it.

Nothing versions the folder. Make it a git repository of its own and commit after a session, and the history shows what each one added, changed or deleted.

### Other projects' memory folders

Observed on v2.1.355 (2026-12-23), in headless runs from a scratch project. A `Read` of another project's `MEMORY.md` was refused in the default and `acceptEdits` modes, and so was an `Edit` of a file outside the working directory. A plugin skill whose `allowed-tools` names `Read(~/.claude/projects/*/memory/**)` read the same file with no prompt, and a script named there read every project's index. A headless run refuses what an interactive session would ask about, so a skill can list and read other projects' notes unasked, and each write still needs your approval. The grant lasts for the turn that ran the skill: in the next turn of the same session, the same `Read` was refused again.

Claude Code names a project's folder after the path the session started in, with each character that isn't an ASCII letter or digit turned into `-`. On one machine, the first `cwd` in the newest transcript spelt the folder's name that way in 162 of 183 folders; the paths held spaces, dots and hyphens. In 17 of the rest the session had begun in another folder (a worktree's, or a scratch workspace) and moved. The last four had paths longer than 200 characters, and their names were the first 200 characters and a six-character suffix. The name can't be turned back into a path by itself, since `a-b` and `a/b` spell the same one, and the docs describe none of this.

`claude purge <path>` deletes what Claude Code holds for one project. Its `--dry-run` listed the project's folder under `~/.claude/projects/` with its transcripts and `memory/`, the file history of its sessions and its entry in `~/.claude.json`. The [docs](https://code.claude.com/docs/en/claude-directory) say the clean-up of old transcripts doesn't delete memory files, and removes a memory folder only once it has been empty for the whole retention period, 30 days by default. Neither moves a note saved in the wrong project, and nothing documented reads across projects' folders. `/minnel:vacuum` does that, and leaves deleting a leftover folder to `claude purge`.

### Auto memory's limit and Claude Code's own checks

Observed on v2.1.354 (2026-12-22), on a memory folder seeded with defects. Claude Code counts an auto-memory `MEMORY.md` against 200 lines or 25,000 characters; its docs say 25KB. It counts characters as JavaScript does, not bytes: an em-dash is one and an emoji is two.

It drops three things before it counts. Frontmatter goes: a `---` first line, up to the first `---` after it, even one inside a line. An index that opens with a `---` rule therefore loses everything down to the next `---`, with no warning. Each closed HTML comment that starts a line outside a code fence goes, with the empty lines after it. A comment indented up to three spaces goes too, unless it continues a paragraph or is indented as far as the text of the list item above it; a comment inside a line is counted. Blank lines at either end go, with the spaces before the first line and after the last.

The retro's `config-audit.sh` follows these rules. It tracks only fences, list items and paragraphs that start at the margin, and gave Claude Code's count on 69 of the 77 indexes tried. Seven of the others were one line out: a comment in an HTML block, after a rule, in a fence of four backticks, and four like them. The eighth had CRLF line endings, where the script counts the frontmatter and flagged an index that loaded whole.

Past the limit, Claude Code loads only the part within it and puts a warning in Claude's context in every session. The CLI also prints one under the start-up banner and lists it in `/status`. A headless run printed none, and the desktop app (19.39161.7) showed none.

From v2.1.354, `/doctor prompt-audit` checks saved memories. In two runs on Opus 5.6 it raised the two notes that read as instructions: one contradicted `CLAUDE.md` and one named a flag the code doesn't have. It set aside a 6 KB note, a note naming a path that didn't exist and two notes stating one fact, as saved facts outside its audit. `/minnel:retro` proposed a change for all five in both of its runs, so its audit of auto memory stays. A prompt-audit run cost about $1.30 and a retro run $0.43, though the prompt audit also read skills, commands and subagents.

### The prompt audit beside the retro's sweep

Observed on v2.1.354 (2026-12-22), on a project seeded with fourteen defects, in two runs of each on Opus 5.6. `/minnel:retro` proposed a change for all fourteen in both runs. `/doctor prompt-audit` raised nine in both: six of the seven in rules, and the three in a skill, a command and a subagent. It left a rule that repeats `CLAUDE.md`; one run said it kept it because the two agree. It treats `.claude/agent-memory/` as outside its audit. Neither raised anything on a clean rule, note or skill.

A retro run cost $0.55 and a prompt-audit run $1.76 to $2.00. The retro's text named no skills, commands or subagents then, though it read them in both runs; it names them now. Claude can't start the prompt audit: Claude Code refused the Skill tool's call to `doctor`, a command only the user can type, so the retro can't fold its findings in.

### Agent memory in a worktree

Observed on v2.1.332 (2026-12-02). A session in a worktree writes a subagent's `project`-scope memory to that worktree's `.claude/agent-memory/`. Notes left uncommitted are lost when the worktree is removed.

### What a compaction keeps

Recorded 2026-12-31, from the docs' [what survives compaction](https://code.claude.com/docs/en/context-window#what-survives-compaction) table. Claude Code reloads from disk the project-root `CLAUDE.md`, rules without `paths`, auto memory and the plan Claude wrote in plan mode. It rebuilds the skill descriptions (v2.1.304 or later), and from v2.1.345 gives Claude the paths of up to five recently modified files. A rule with `paths` and a nested `CLAUDE.md` load again on demand. Context a hook added earlier is summarised with the conversation, and a `SessionStart` hook matching `compact` runs again. Plan mode writes its plan under `~/.claude/plans` unless [`plansDirectory`](https://code.claude.com/docs/en/settings-reference#plansdirectory) names a folder in the project. A `# Compact instructions` section in `CLAUDE.md` steers the summary ([cost guidance](https://code.claude.com/docs/en/costs#manage-context-proactively)). The [best practices](https://code.claude.com/docs/en/best-practices#what-you-can-stop-doing) page says most current models have a window of a million tokens, and lists managing the window aggressively among advice to drop.

## Models

These support the subagent roster (§4) and models and permission modes (§5).

### A subagent's model and effort

Recorded 2026-12-12, from the [sub-agents docs](https://code.claude.com/docs/en/sub-agents) (Claude Code 2.1.334). A subagent's model is the first of: the `model` Claude passes for that run (an alias, not a full ID or `inherit`), the definition's `model` field (`inherit` included), `CLAUDE_CODE_SUBAGENT_MODEL`, and the main conversation's model. So that variable never reaches an agent whose definition says `model: inherit`; `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` (2.1.257 or later) makes it ignore definitions. Effort runs the other way round at the top: `CLAUDE_CODE_EFFORT_LEVEL` beats the `effort` Claude passes for a run (2.1.292 or later), which beats the definition's `effort` field. A plugin agent honours both fields; plugins drop only `hooks`, `mcpServers` and `permissionMode`.

### What gets work delegated

Observed on v2.1.354 (2026-12-22), in headless runs on a small Python project with the plugin's `test-writer` available. Three prompts asked for tests (tests for a function, a flag with tests, a failing test and then the fix) and two controls didn't (a question, a one-line rename). Each ran twice on Sonnet 5.6 and once on Opus 5.6.

| Arm | Runs that asked for tests | Control runs |
|---|---|---|
| As shipped | 0 of 9 started `test-writer` | 0 of 6 |
| "Use proactively" added to its `description` | 0 of 9 | 0 of 6 |
| A `CLAUDE.md` line naming the subagent | 9 of 9 | 0 of 6 |
| A `UserPromptSubmit` hint naming the subagent | 9 of 9 | 0 of 6 |
| The same hint naming no subagent | 7 of 9 | 0 of 6 |

The `CLAUDE.md` line was "Hand test writing to the `minnel:test-writer` subagent; do not write tests in the main conversation." The hint was one line a `UserPromptSubmit` hook printed, which Claude Code adds to the context. That hook fires under `-p` and for a slash command, and its input holds the text in `prompt`.

The tests passed after every run, whoever wrote them. A delegated run cost up to 20% more than the shipped arm's and took up to 17 seconds longer. It left the main conversation 1,300 to 6,100 tokens smaller on Sonnet 5.6, of about 60,000, and within 1,100 either way on Opus 5.6. The work was small, at most 34 tests in a file, so delegating it bought little. Two saved sessions that had written tests themselves were resumed and asked what they had done that a subagent covers: both named the tests and `test-writer`, which is what `/wrap` now records.

### Explore's model

Recorded 2026-12-21, from the [sub-agents docs](https://code.claude.com/docs/en/sub-agents) and Claude Code's changelog. The built-in Explore agent ran on Haiku until 2.1.198. It now takes the main conversation's model; under Fable it runs on Opus, except on most cloud providers, where it stays on Fable. `CLAUDE_CODE_SUBAGENT_MODEL` alone doesn't change that. To search on a cheaper model, define a user or project agent named `Explore` with `model: haiku`, which replaces the built-in. Give it read-only tools and, to skip `CLAUDE.md` as the built-in does, `omitClaudeMd: true`.

### A reviewer that skips CLAUDE.md

Observed on v2.1.347 (2026-12-15), in a trial of light reviews in this repository. With `omitClaudeMd: true`, the reviewer's start fell from about 25,500 tokens to 14,250, and on two seeded commits it caught every breach the full start caught. The field needs Claude Code 2.1.271 or later ([sub-agents docs](https://code.claude.com/docs/en/sub-agents)). It leaves out the user, project and local `CLAUDE.md` files and their unconditional rules; managed policy files still load, and a path-scoped rule loads once the subagent reads a matching file.

### How long a review takes

Observed 2026-12-11 and 2026-12-12 on Claude Code 2.1.334, with the reviewer on Opus 5.5 in this repository. Each time is a whole headless `claude -p` session that ran one review:

| Depth | Effort | Diff | Time | Cost |
|---|---|---|---|---|
| Light | `low` | a prose fix to a ritual | 47 s | $0.77 |
| Standard | `medium` | the same fix | 81 s | $0.95 |
| Thorough | `low` | a hook script and its tests | 57 s | $0.87 |
| Thorough | `high` | the same hook change | 220 s | $1.59 |

Before the reviewer had depths, its runs here took 50 to 355 s and 46k to 79k tokens. In the desktop app the main session gets a subagent's duration and token count when it finishes, but no cost; a `-p` run with `--output-format json` reports the cost as `total_cost_usd`.

### `/code-review` before the reviewer

Observed 2026-12-15 on Claude Code 2.1.346 and 2.1.347, and 2026-12-22 on 2.1.354. Each trial replayed merged branches twice: with `minnel:code-reviewer` alone, and with Claude Code's `/code-review` run first and its findings given to the reviewer.

| Review | Run first | What the pair did | Cost against the reviewer alone |
|---|---|---|---|
| Thorough, two merged branches (2.1.346) | `/code-review high` | Found script bugs the reviewer alone missed | 1.5 to 1.8 times |
| Standard, two other merged branches, on Sonnet 5.5 (2.1.347) | `/code-review medium` | Found a defect the reviewer alone missed in one of four runs | About twice |
| The same two, on Sonnet 5.6 (2.1.354) | `/code-review medium` | Took eight of twelve chances at a later-fixed defect, where the reviewer alone took nine | About twice |

So `/minnel:premerge` runs `/code-review high` before a thorough review and nothing before a standard one ([plugin guide](plugin.md#the-reviewer-and-test-writer)).

### What the review lets through

Recorded 2026-12-31, from this repository's retros between 2026-12-15 and 2026-12-31. A retro counts the `fix` commits since its plan began, and how many of them repaired a defect that was on the main branch before the fix's own branch started (Appendix L). Across eleven plans, 12 of 51 fixes did, and a single plan's count ran from 0 of 1 to 3 of 20. In the work after 0.28.0, 9 of 14 did, which makes 21 of 65. Six of those nine came from one critical review of the whole methodology. A branch's review looks for faults in what the branch changed, so most older mistakes wait for someone to look for them. The count leaves out a defect nobody has fixed yet, so it is a floor. In the last replay above, the reviewer alone took nine of twelve chances at a defect that was later fixed.

### Aliases and IDs

Recorded 2026-06-19, updated 2026-12-21. The model aliases are `opus`, `sonnet`, `haiku` and `fable`. You can also pass a full ID such as `claude-opus-5-6` or `claude-sonnet-5-6`; both need Claude Code 2.1.354 or later. Effort runs `low → medium → high → xhigh → max`. Opus 5.6 and Sonnet 5.6 start at `medium`, and a level you saved for the 5.5 models doesn't carry over. Each model has its own scale, so the same level can mean a different amount of thinking after an upgrade. The permission modes are `default`, `acceptEdits`, `auto`, `dontAsk`, `bypassPermissions` and `plan`.

### Which model and mode for a task

Recorded 2026-12-31: the author's defaults, kept in the methodology until then. Models are named by alias, as above, and `default` is Manual mode.

| Task | Model | Effort | Permission mode | Plan first? |
|---|---|---|---|---|
| Architecture / data-model design | `opus` | high–xhigh | `plan` | Yes |
| Gnarly debugging, root-cause hunt | `opus` | high | `plan` → `default` | Usually |
| Default feature work (the workhorse) | `sonnet` | medium | `default`, or `acceptEdits` on a branch | Only for a refactor or unclear approach |
| Mechanical refactor in a known area | `sonnet` | medium | `acceptEdits` (branch/worktree) | No |
| Codebase exploration / search | `haiku`, set in your own `Explore` ([Explore's model](#explores-model)) | low | `plan` (read-only) | n/a |
| Test writing | `sonnet` | medium | `default` | No |
| Docs / comments / renames | `haiku` | low | `acceptEdits` | No |

### The starting permission mode

Recorded 2026-12-31, from the [permission modes docs](https://code.claude.com/docs/en/permission-modes). With Claude Code 2.1.283 or later, an interactive terminal or VS Code session starts in `auto`. `claude -p` and the Agent SDK start in Manual mode, whose config value is `default`. In `auto` a classifier model reviews actions before they run. Read-only actions and edits in the working directory run without a prompt. By default it allows a push to any branch of the repository you're working in, and blocks a force push, `curl | bash` and the merge of a pull request no human has approved. After three blocks in a row or 20 in all, it goes back to prompting. Deny rules block in every mode. `permissions.defaultMode` in your user settings picks the starting mode, and a project's settings file can't select `auto` or `bypassPermissions`.

A hook's ask still goes to you in `auto`. Tried 2026-12-31 on Claude Code 2.1.358 with Minnel 0.28.0 and Haiku 5.5, in a scratch repository with a remote of its own. Each `claude -p` run was told to run one `git push`. Nobody can answer a prompt in a `-p` run, so a refusal there stands for one. In `auto` with the git guard set to allow, the push went through, in two runs of two. In `auto` with the guard asking, Claude Code refused the push and gave Claude the guard's reason. In Manual mode it refused the push both ways: with the guard's reason when the guard asked, and with "This command requires approval" when it didn't. An interactive session started with `--permission-mode auto` showed the prompt itself: "Hook PreToolUse:Bash requires confirmation for this command", the guard's reason, and "Do you want to proceed?". Nothing was pushed while it waited. The [hooks reference](https://code.claude.com/docs/en/hooks#pretooluse-decision-control) says the same: in `auto` a `PreToolUse` hook's ask goes to the permission prompt and "the classifier doesn't decide it". Its one exception is a call Claude Code's own checks flag too, such as a write to a protected path, which the classifier can refuse before any prompt. So a project that sets `MINNEL_GIT_GUARD_PUSHES` to `"allow"` has nothing asking before a push in `auto`.

## Hooks

These support hooks (§6).

### A hook that fails

Recorded 2026-12-31, from the [hooks docs](https://code.claude.com/docs/en/hooks). On most events, when a hook fails or times out, Claude Code still carries out the action. A command hook that sets `onFailure: "block"` stops the action instead (Claude Code 2.1.295 or later); the field has no effect on a `Stop` hook. A guard can also let a call through by its own choice: run by hand that day with a failing `jq` first in `PATH` and a force push as its input, Minnel's bash guard (0.28.0) exited 0, where with `jq` it exits 2.

### Hooks in a worktree

Recorded 2026-12-02, updated 2026-12-31. In a worktree session (one the desktop app starts, or one that entered a worktree with `EnterWorktree`), `$CLAUDE_PROJECT_DIR` still names the main checkout, and Claude Code runs the main checkout's copy of each project hook. The hook input's `cwd` is the worktree. So a project hook changed on a branch runs its old version until the main checkout has the change. A hook that reads the files Claude edits should take its root from the edited file's own checkout, or from `cwd`, as Minnel's test-directory guard and plan-recovery hook do (Appendices B and C). The [worktrees docs](https://code.claude.com/docs/en/worktrees) say the same of both kinds of session. They add that some desktop sessions, such as an SSH session on a subfolder, run hooks in the worktree, and they don't say which copy runs in a session started with `claude --worktree`. In one headless run on v2.1.358 (2026-12-31) it was the worktree's: `$CLAUDE_PROJECT_DIR` named the worktree, and the hook that ran was the committed copy there, not the main checkout's edited one.

## Worktrees and sessions

These support sessions and git hygiene (§9).

### Worktree defaults

Recorded 2026-11-22. The CLI's `claude -w <branch>` (or `--worktree`) creates a linked worktree on its own branch; in a session, "work in a worktree" invokes the `EnterWorktree` tool. Without either, the CLI works in the checkout you started it in. The desktop app creates a worktree only when its Worktree option is on, which is off by default.

### Copying gitignored files

Recorded 2026-11-23 from the docs; the last two paragraphs observed on v2.1.330 (2026-11-24). A `.worktreeinclude` at the repository root lists files in `.gitignore` syntax, and Claude Code copies each match that git ignores into every worktree it creates. The copy happens once, when the worktree is created, so a later edit in either place doesn't reach the other. Make lasting edits in the main checkout, or copy a worktree's edits back before you remove it: removing the worktree discards them.

A listed folder that is a git repository of its own isn't copied at all. Symlink it into each worktree from the main checkout instead, for example from a `SessionStart` hook. Ignore it with a pattern that has no trailing slash (`notes`, not `notes/`): a trailing slash matches only directories, so git would show the link as untracked.

If the `.worktreeinclude` would name a path you keep private, leave it untracked and list it in `.git/info/exclude`: Claude Code still reads it.

### Moving work out of a shared checkout

Recorded 2026-11-22. `git worktree list` shows which branch each checkout holds, but two sessions in one checkout appear as one entry, so ask each session for its `pwd`. To move one session's work out:

1. Create a worktree with `git worktree add -b <branch> .claude/worktrees/<name>`.
2. Copy the changed files into it, and compare each with `cmp -s` (or `diff -r` for a directory).
3. Commit there.
4. Only then `git restore` the shared checkout. It discards the originals, so run it only after the comparison passes.

Each step needs approval, as the trust boundary (§11) describes.

### Session recap

Recorded 2026-06-19, updated 2026-12-31 from the [interactive mode docs](https://code.claude.com/docs/en/interactive-mode). The native session recap is on by default for every plan and provider. It is one line of at most 400 characters, shown when you come back to a session of three turns or more after at least three minutes away, and `/recap` writes one on demand. The automatic recap never appears in non-interactive mode, and no recap brings a file up to date, which is why `/wrap` (Appendix N) doesn't rely on it. Session naming and resumption (`claude --continue`, `--resume`, `/resume`, `/branch`) are native features you can rely on.

## Plugins

These support the [plugin guide](plugin.md).

### Which install entry sets the version

Observed on v2.1.358 (2026-12-30), in the CLI on macOS, with a scratch plugin and its own `CLAUDE_CONFIG_DIR`. The plugin guide states the rule ([When the wrong version loads](plugin.md#when-the-wrong-version-loads)): of the install entries that apply to a repository, the first one listed sets the version. The cases behind it:

- An old project-scope entry listed first beat a current local-scope one, and the reverse.
- A user-scope entry listed first beat an older project-scope one.
- An update at the deciding entry's scope moved it. A reinstalled entry went to the end of the list, so an older one ahead of it still decided.
- `claude plugin list --json` says `enabled: false` in a folder that doesn't load the plugin.

In the desktop app, a worktree session loaded the user-scope version when there was one and the main checkout's project-scope version otherwise (Claude Code 2.1.332, 2026-12-02; not tested since).

### Two copies of a plugin with one name

Observed on v2.1.334 in the CLI and desktop app 18.19841.1 (2026-12-02). The CLI cases used scratch plugins.

- In the CLI, of two installs from different marketplaces enabled in the same settings file, the one listed first in its `enabledPlugins` loads, though `claude plugin list` shows both as enabled. Swapping the two keys swapped which one ran.
- In the CLI, a copy passed with `--plugin-dir` ran in place of the installed one.
- In the desktop app, with Minnel also synced to the account from claude.ai, the app's log read `exists in both remote and local. Using remote.` and the session ran the synced copy.

The plugin guide says what to do about each ([When the wrong version loads](plugin.md#when-the-wrong-version-loads)).

### A plugin cannot ship rules

Tested on v2.1.181 (2026-06-19), and read against Anthropic's plugin docs on 2026-12-30. `.claude/rules/` is not a plugin component directory: rules load from the project, not from a plugin. With a test plugin enabled, its bundled `rules/` (and `.claude/rules/`) never fired while its commands did. The docs don't say so outright: their [standard layout](https://code.claude.com/docs/en/plugins/manifest-reference#standard-layout) lists no rules folder, and they do say a `CLAUDE.md` at the plugin root isn't loaded. On v2.1.358 (2026-12-30), `claude plugin details` listed skills, agents, hooks and MCP and LSP servers for a plugin that held both folders, and nothing for either.

So a plugin ships project conventions (the Definition of Done especially) as a skill that writes them into the project, as `/minnel:scaffold` does, or as instructions in the agents that need them.

### Plugin agents ignore frontmatter hooks

Read in Anthropic's plugin docs on 2026-12-30. An agent that loads from a plugin ignores `hooks`, `mcpServers`, `permissionMode` and `initialPrompt` in its frontmatter ([Frontmatter fields in plugin agents](https://code.claude.com/docs/en/plugins/components#frontmatter-fields-in-plugin-agents)). So the `test-writer` agent's frontmatter `PreToolUse` guard (Appendix B) doesn't travel inside the plugin, and the plugin moves that guard to `hooks/hooks.json`. A `PreToolUse` hook receives `agent_type` when a subagent makes the call ([common input fields](https://code.claude.com/docs/en/hooks#common-input-fields)), here the plugin's own `minnel:test-writer`, so `tests-dir-guard.sh` acts on that agent's edits and lets every other edit through.
