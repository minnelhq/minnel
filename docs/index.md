# Minnel

A file-first way of working with [Claude Code](https://code.claude.com/docs/en/overview), for
experienced solo developers.

Long Claude Code sessions lose things. Compaction, which summarises a long conversation to free
context, can drop the plan. A restart forgets what was decided, and a rule in `CLAUDE.md` holds
only while the model remembers it. Minnel answers with two habits. What must survive goes in
files: the plan, the decisions, the backlog and the changelog. What must hold is checked by hooks
and, before merge, by a review subagent. Hooks are scripts Claude Code runs at set points in a
session, such as before or after a tool call, so they don't depend on the model remembering. The
subagent is a separate AI assistant with its own context and instructions.

## Quick start

The guards need `jq`. On Claude Code 2.1.292 or later, try Minnel in one repository first. Run this
in it:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope local
```

Then start a session there and run `/minnel:scaffold`. It asks for the project's conventions, fills
in the project files with them, and reports what's left to fill, starting with the invariants.

This install loads in that repository alone, its worktrees included, and edits no tracked file. To
use Minnel in every repository, install it at user scope instead:

```bash
claude plugin install minnel --marketplace minnelhq/minnel --scope user
```

Its guards then check every `Bash` command Claude runs, in every repository, and each `git push`
waits for your approval until a project changes that.
[Remove Minnel](plugin-guide.md#remove-minnel) says how to move from a trial to user scope, turn
Minnel off or take it out.
[Install this plugin](plugin-guide.md#install-this-plugin) covers older versions, install scopes
and updates.

## Read more

- [The methodology](methodology.md): what each piece is for, and why.
- [Field notes](field-notes.md): Claude Code detail that changes with its version, dated.
- [Worked example](worked-example.md): one real task traced end to end.
- [Appendices](appendices/README.md): the drop-in artefacts, for adopting Minnel without the
  plugin.
- [Plugin guide](plugin-guide.md): what the plugin installs, and how to configure, update and
  remove it.
- [Roll your own plugin](roll-your-own-plugin.md): packaging your own setup, with Minnel's plugin
  as the example.

This site follows `main`, so it can show changes no release includes yet. The source is on
[GitHub](https://github.com/minnelhq/minnel), with the
[changelog](https://github.com/minnelhq/minnel/blob/main/CHANGELOG.md), and is licensed
Apache-2.0.
