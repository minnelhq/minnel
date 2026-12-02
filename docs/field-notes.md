# Field notes

*Claude Code detail behind the methodology's guidance, each note dated and, where it was observed rather than read in the docs, with the version. Last updated 2026-12-02.*

The [methodology](methodology.md) states the practice. These notes hold the detail that changes with Claude Code's version, and the step-by-step procedures the methodology points to. Claude Code moves quickly, so check a note against your installed version (`claude --version`) and the [Claude Code docs](https://code.claude.com/docs/en/overview) before relying on it.

## Context and memory

These support §1.

### User rules with a paths list

Observed on v2.1.273 (2026-11-23). A user rule in `~/.claude/rules/` with `paths` frontmatter loads as a project `.claude/rules/` file does: when Claude reads, writes or edits a matching file. One without `paths` loads at launch. User rules load before the project's `.claude/rules/`, and neither overrides the other.

### Tool Search

Recorded 2026-06-20, from the docs. Tool Search is on by default: it defers each MCP server's full schemas and loads only tool names until Claude reaches for one. Tune it with `ENABLE_TOOL_SEARCH`. `auto:N` defers only once the combined tool definitions across all servers would exceed N% of the window, and `false` turns deferral off. To load one server eagerly again, set `alwaysLoad: true` on it in `.mcp.json`. Deferral needs a model that supports tool-reference lookups, so a Haiku-backed agent, such as the built-in Explore (§4), loads everything.

### Agent memory in a worktree

Observed on v2.1.332 (2026-12-02). A session in a worktree writes a subagent's `project`-scope memory to that worktree's `.claude/agent-memory/`. Notes left uncommitted are lost when the worktree is removed.

## Models

These support §5.

### Aliases and IDs

Recorded 2026-06-19, updated 2026-11-24. The model aliases are `opus`, `sonnet`, `haiku` and `fable`. You can also pass a full ID such as `claude-opus-5-5` or `claude-sonnet-5-5`. Effort runs `low → medium → high → xhigh → max`. The permission modes are `default`, `acceptEdits`, `auto`, `dontAsk`, `bypassPermissions` and `plan`.

## Hooks

These support §6.

### Hooks in a worktree

Recorded 2026-12-02. In a worktree session (one the desktop app starts, or one that entered a worktree with `EnterWorktree`), `$CLAUDE_PROJECT_DIR` still names the main checkout, and Claude Code runs the main checkout's copy of each project hook. The hook input's `cwd` is the worktree. So a project hook changed on a branch runs its old version until the main checkout has the change. A hook that reads the files Claude edits should take its root from the edited file's own checkout, or from `cwd`, as Minnel's test-directory guard and plan-recovery hook do (Appendices B and C).

## Worktrees and sessions

These support §9.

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

Each step needs approval, as §11 describes.

### Session recap

Recorded 2026-06-19. The native session recap (`/recap`) is rollout-flagged, depends on the provider, and is skipped in non-interactive modes, which is why `/wrap` (Appendix N) doesn't rely on it. Session naming and resumption (`claude --continue`, `--resume`, `/resume`, `/branch`) are native features you can rely on.
