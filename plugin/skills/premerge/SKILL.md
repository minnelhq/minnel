---
name: premerge
description: Start Minnel's pre-merge review of the branch. Works out the range, proposes a depth, passes the recorded check results to the code-reviewer subagent, and reports its findings with duration and tokens. Run it before merging a branch, and to re-run the review after fixes.
argument-hint: "[light|standard|thorough] [range]"
---

Start the pre-merge review of this branch: the `code-reviewer` subagent, checking the branch
against the Definition of Done. It changes no file except the record of the run in the
active plan, and never edits a PR. Fix what the review finds as a separate step. Claude
Code's bundled `/code-review` skill is a separate tool, and a run of it is not this review.

1. **The range.** Find the main branch (`git symbolic-ref --short refs/remotes/origin/HEAD`,
   else `main`) and the merge base with `git merge-base`. A first review covers
   `<merge base>..HEAD`. A re-run covers only the commits since the last run,
   `<head it reviewed>..HEAD`, from the run's record (step 8), except a deeper re-run, which
   repeats the last run's range. Use a range the user named instead. Name any uncommitted
   change: the review covers commits, so commit it first or say it is left out.
2. **Whether to run it.** Skip the review on a branch the project's working agreement names
   as trivial, and say so. For a re-run, follow the re-run rules below; when they say no
   re-run is due, say why and stop.
3. **The depth.** Propose one, with its reason in one line, unless the user named one:
   - light (effort `low`) for prose, config, docs and a release cut;
   - standard (effort `medium`) for an ordinary code change;
   - thorough (effort `high`, and ask the subagent for a thorough review) when the change
     touches a hook, guard or script, security or data handling, or an invariant, or is
     large.

   When the change fits more than one, take the deepest. Tiers the project sets in its
   working agreement or Definition of Done win over these.
4. **The recorded checks.** Find the commands the Definition of Done names that the author
   already ran: in the active plan's Deviations, else the PR description
   (`gh pr view --json body`). Pass each record as written, with its result and the commit
   it ran on, so the reviewer can cite it rather than run the command again.
5. **Tell the user** the depth and a rough time, taken from earlier runs recorded in the plan,
   the PR description or this session. Say when it is a guess.
6. **The bug hunt, for a thorough review.** When the review is thorough, first run Claude
   Code's bundled skill `/code-review high` on the step 1 range, as a revision range
   (`/code-review high <base>..HEAD`), so it sees the local commits a PR target would miss.
   Never pass `--fix` or `--comment`. It hunts for bugs in the code, and the reviewer then
   judges its findings beside the Definition of Done. Wait for its findings before step 7:
   in a terminal it runs as a background subagent, and they arrive when it completes. Skip
   this step for a light or standard review, and where `/code-review` isn't available: the
   reviewer then does the hunt itself.
7. **Start `code-reviewer`** (`minnel:code-reviewer` when it comes from the plugin) at that
   effort. For a light review, pass `model: sonnet`: in a trial on prose and docs it found
   what a larger model found, for fewer tokens at a lower price. Where the project's working
   agreement names a model for the reviewer, pass that one instead, at every depth. Brief it
   with the range, the depth, the records and any `/code-review` findings as written, and
   nothing else: it reads the diff and the Definition of Done itself.
8. **Report** its findings as it grouped them (Critical, Warning, Suggestion), with each
   `/code-review` finding once, as the reviewer rated it, then the durations and tokens of
   both runs as their results give them. Give the reviewer's closing line on its memory
   notes too, and say that any it changed are still to be committed on this branch. In the
   desktop app, `/code-review` also lists its own findings at its own severities: say that
   the ratings in the report are the reviewer's. Record the run in the active plan's
   Deviations as a dated `review:` line (depth, range, duration, tokens, outcome), so a
   re-run can start from its head, such as
   `- 2026-12-23 — review: light, a7cbbe0..6f95930, 21 s, 37,842 tokens, 1 Warning`. Under
   it add one line for each finding: its severity, its file where it has one, and what it
   found, in a dozen words or fewer, such as
   `  - Warning · docs/guide.md · an inserted sentence rebinds "it" in the next one`.
   A re-run adds lines only for findings no earlier run on the branch recorded. /retro
   reads these lines for kinds of finding that recur. With no active plan, give the user
   the record and its lines to add to the PR description.

Re-run rules:
- A fix for a Critical finding always gets a re-run.
- Otherwise re-run at most once on a branch: after a Warning fix that changes code or
  published docs, or after commits that aren't fixes for its findings or the reviewer's
  memory. Skip it when the new commits would count as a trivial branch on their own, or
  when a Warning fix to prose takes the wording its finding suggested verbatim.
- When the report says the change needed more depth than the run gave it, re-run once on
  the same range at the depth it names. That re-run doesn't count as the once-at-most one.
- After the last run, check each later fix against its finding yourself, and later new work
  against the Definition of Done.
