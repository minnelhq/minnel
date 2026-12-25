---
name: vacuum
description: Sweep Claude Code's auto memory across every project on this machine — find notes saved in a project they aren't about and say where each belongs, and name the folders that finished projects left behind. Changes nothing until approved.
allowed-tools:
  - Bash(${CLAUDE_PLUGIN_ROOT}/scripts/memory-folders.sh *)
  - Read(~/.claude/projects/*/memory/**)
disable-model-invocation: true
---

Sweep auto memory across my projects. Claude Code keeps each project's notes in a folder of its
own under `~/.claude/projects/`, and nothing else looks across them: `/minnel:retro` audits only
this project's. Draft only: change nothing until I approve.

1. Run `${CLAUDE_PLUGIN_ROOT}/scripts/memory-folders.sh "$ARGUMENTS"` and start from its
   output: each memory folder with its project's path, whether that path still exists, its
   counts, its index and the notes the index doesn't name. An argument names another projects
   folder, such as `$CLAUDE_CONFIG_DIR/projects` when that variable is set; with none it reads
   `~/.claude/projects`. This skill allows reads under `~/.claude/projects` only, so with an
   argument tell me that Claude Code asks before each read. A folder moved with
   `autoMemoryDirectory` isn't there, so say that this sweep doesn't see one.
2. **Misplaced notes.** Go through each index, this project's included, and pick the notes that
   aren't about the project whose folder holds them: a note about another project, or a fact
   about me that holds in every project. Read a note before you judge it: its index line is a
   hook, not the note. Use the Read tool, one call a note, which this skill allows for these
   folders; a shell command that reads them makes Claude Code ask me first. For each, say where
   it belongs:
   - another project's folder, by name, when the note is about that project. Check that
     folder's index and its notes the index doesn't name: if it already holds a note with the
     same file name, say so and propose no move that would overwrite it;
   - my own rules (`~/.claude/CLAUDE.md` or `~/.claude/rules/`), when it holds everywhere. Give
     me the text to place there; don't write it;
   - nowhere, when it is out of date or the folder it belongs in already says it.

   This sweep moves notes; it doesn't prune them. A note that sits in the right folder stays,
   however stale, repeated or long: that is for `/minnel:retro`, run in that project.
3. **Leftover folders.** List two kinds apart, with a line on what each folder's notes are
   about:
   - gone: the script says the project's path is gone, or that no folder matches the folder's
     name. The second can also mean a path the script can't spell (one with a character outside
     ASCII, or longer than 200 characters), so say that;
   - quiet: the project is still there, and its folder holds at most two notes with nothing
     changed in the last 30 days. The script counts a session in a worktree or subfolder
     under the project's folder as a change. It can't see a worktree kept elsewhere, so say
     that a quiet folder may still be in use from one.

   Where the script gives a path, give `claude purge --dry-run <project path>`, which lists what
   the real command would delete: the project's transcripts and history as well as its memory.
   For a quiet folder, say that the purge would take a live project's history, and that deleting
   its notes by hand is the smaller step. For a folder whose name is longer than 200 characters
   the path may be a subfolder's, so say to check it before running the command. Where the
   script gives no path, say so and give no command. Delete nothing, and don't run
   `claude purge` yourself. Leave the empty folders the script counts: Claude Code removes one
   once it has stayed empty for its retention period.
4. Report the misplaced notes first (the note, the folder it is in, where it belongs, and a
   line of reason), then the leftover folders, then the script's closing counts. Say so plainly
   when there is nothing to move and nothing left over.
5. When I approve, move each note I approved for another project's folder, and nothing else.
   Tell me first that Claude Code asks me to allow each read and each write outside this
   project: what this skill allows ends with the turn that ran it. For each note, check again
   that the other folder holds no file of its name, and stop if it does. Then write the note
   there as it is, frontmatter included, add its line to that folder's `MEMORY.md`, and delete
   the note and its line from the folder it left. If a step is refused, say which, and what
   that leaves half moved. If the other project has no memory folder yet, don't make one: its
   name isn't documented, so give me the note to save from a session there.
6. A note bound for my rules stays in its folder until I tell you its text is placed. A note
   that belongs nowhere is deleted only when I name it and say to delete it. Where a memory
   folder is a git repository, leave the commit to me. End with the folders you changed.
