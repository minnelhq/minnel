# A worked example: a headline for each session summary

*Companion to "Minnel: a file-first operating model for Claude Code". Last updated 2026-12-31.*

---

This is one real change traced through the core loop (§2), with what it left behind and what it
cost. It comes from [gleanings](https://github.com/tcrossland/gleanings), a small Python
command-line tool by Minnel's author that archives Claude Code sessions, searches them and
summarises them on request. The change ran on 2026-12-29, on Claude Code 2.1.358 with Opus 5.6.
Read it as a retrospective, not a tutorial: parts of the loop were skipped, and this page says
which.

The [plan file](https://github.com/tcrossland/gleanings/blob/main/docs/plans/archive/headline.md)
is in the repository as the work left it. What Claude and the developer said to each other comes
from the session's transcript.

## The task

`gleanings summarise` sends a session to a model and keeps a summary: the goal, what was done and
what was left undone. Sessions were listed by title, and the titles were poor. Of 655 sessions
where something was said, 195 had none and 55 shared theirs with another. The backlog item was a
headline of a few words for each summary, shown wherever a session is listed. It had to come
before the 610 sessions without a summary were paid for, since adding it later meant paying
again.

## Plan: is one warranted?

The developer asked for a plan "if a plan is warranted". Claude read the code and the data, then
answered:

> A short plan is warranted. The code change is small, but it alters a file that costs money to
> make, and the wording needs a paid trial.

The draft had two stages. Each named its files, its tests and the model to run it, and each had
acceptance criteria that could fail. Stage 1's:

> Acceptance: all 20 answers are in the right form; at least 18 headlines are true to their
> session and name its main work; the user accepts them. If not, change the wording and send the
> 20 once more. If that fails too, stop and ask.

It also said what was out of scope, with a reason for each item, and what the trial would cost.

## Challenge: it came from a change of scope

Nobody ran Challenge by name, and the plan records none. A request to widen the plan did its job.
The developer asked for a third thing: offer to rename the session itself, by writing to Claude
Code's own transcripts. Claude's first line was that this "reverses the project's first
invariant", which is never to write to that folder. It then checked the facts, read-only, and
came back with two findings against the plan it had just drafted:

- The desktop app keeps each session's title in a file of its own, so a title written to the
  transcript might never show. Nearly all the sessions had come from the app.
- Of the 195 untitled sessions, 161 had run in temporary folders and looked like test runs. That,
  it said, "makes headlines less valuable than I claimed in the draft".

Both went into the plan. The figures were corrected and the trial's sample changed. Renaming
became Stage 3, and its first step was a test of the doubt: add a title to one made-up session
and see whether the app shows it. "If it doesn't, stop and ask."

The plan was committed as `docs/plans/headline.md`
([15af0bc](https://github.com/tcrossland/gleanings/commit/15af0bc)) before any code.

## Execute: a trial with a number to beat

Stage 1 ([9026860](https://github.com/tcrossland/gleanings/commit/9026860)) added the headline to
the request `summarise` already makes, as the last thing asked for:

```text
headline: a name for the session, to tell it apart in a list of hundreds, in four to ten
words. Say what was worked on and what was done, such as "Add a CSV export to the tide
tables". If there were several pieces of work, name the largest, or the largest two. Use
only what the parts above say. Don't end it with a full stop.
```

Claude stopped before sending anything, and asked for approval with the cost. Twenty sessions
went to Haiku 5.5 for $0.04. Claude read each headline against its session and failed two: one
was too general, and one linked two true facts wrongly. That left 18 of 20, the minimum the plan
had set. "The trial just passes on my reading", it reported, and added that it had read the ten
longer sessions only in part. The developer read the 20 beside their titles and accepted them.

Part-way through the stage the conversation ran out of context and was compacted. The summary
named the plan file, and the work went on from it.

## Accept: prompted by a hook, and incomplete

The developer came back 48 minutes later. The session resumed, and the plan-recovery hook (§3)
added this to the context:

```text
Active plan: docs/plans/headline.md, at Stage 1 — Write it, and try the wording [current].
Read that stage of the plan before continuing its work, and run the accept skill before
marking the stage done.
```

Claude ran `/minnel:accept` six seconds later. It ran the tests and the linter, then went on to
Stage 2. It never wrote the list the skill asks for: each Definition of Done item with its
evidence and a PASS or FAIL. The stage's own bar had been met in plain sight, and nobody noticed
the list was missing. Stage 2 had no Accept run by name. Claude reported its checks and recorded
them in the plan's Deviations.

## Review

Stage 2 ([4a87303](https://github.com/tcrossland/gleanings/commit/4a87303)) put the headline
first in `list`, `search` and `summarise`. Before the review, the plan recorded the checks with
their commit: 133 tests passing, the linter clean, and 15 faults put into the new code, each
caught by a test.

The `code-reviewer` subagent (§4) read the branch at standard depth. It took 54 seconds and found
nothing Critical, no Warning and three Suggestions. The first mattered. The plan promised that a
paid answer without a headline is still kept. The reviewer ran the parser on made-up answers and
showed that a label in a slightly different form, such as `**HEADLINE:**`, lost the whole answer.
That hadn't happened in the 20 trial answers, and the 610 were still to be paid for.

All three were fixed with tests
([38a1429](https://github.com/tcrossland/gleanings/commit/38a1429),
[b217480](https://github.com/tcrossland/gleanings/commit/b217480)). Claude checked each fix
against its finding and ran no second review, since Minnel's rules don't call for one after
Suggestions. The developer's part in the stage was three decisions: accept the headlines, fix all
three, merge.

## A stage dropped on evidence

Stage 3 began with its test. Claude added one title line to the transcript of a throwaway
session. The app still showed the old title, before a restart and after one. The plan said to
stop and ask, so Claude did, and recommended dropping the command. The developer agreed, and the
plan's Decisions record it:

> no `rename` command, so `gleanings` still never writes to `~/.claude/projects`. The desktop app
> ignores a title added to a transcript, and 667 of the 671 transcripts looked at came from the
> app.

The stage's heading now reads `[dropped 2026-12-29]`, with seven steps unticked beneath it. The
doubt raised at planning cost one experiment. Building the command first would have cost a
thorough review and a change to the project's first invariant.

The same branch carried two small fixes that weren't in the plan, which its Deviations name. A
light review of the branch took 24 seconds. Its one Suggestion was about the plan file: the
newest Deviations sat above older ones. The reviewer also said the code called for a standard
review, not the light one it was asked for, and read what a standard one would have added.

## What it cost

The change is about 300 inserted lines in 15 files, and the suite grew from 124 tests to 140.
From the first request to the close took 73 minutes.

| Part | Time | Main conversation | Beside it |
|---|---|---|---|
| The plan and the change of scope | 6 minutes | $1.52 | |
| Stage 1 and the trial | 51 minutes, 48 of them the developer's reading | $2.46 | $0.04 for the trial |
| Stage 2, the review and its fixes | 8 minutes | $2.19 | $0.47 for the review |
| The merge, the Stage 3 test and the close | 8 minutes | $3.53 | $0.15 for the review |

That is about $10.40 in all, at the API's list prices; on a subscription it shows the size of the
work, not a charge. The main conversation's figures come from the transcript's own usage records,
and the reviews' are as the session reported them. Over four fifths of the main conversation's
cost was context: the session had been running since the morning, and each request read nearly
300,000 tokens of it again. A session started for the plan would have cost less.

## What went wrong, and what this doesn't show

- **Accept's list was never written.** The check ran as a habit and left no record.
- **Nothing was fed back.** The plan's Corrections section is empty and it has no `retro:` line,
  so the missing list changed no rule.
- **Stage 2 ran on Opus 5.6**, though the plan named Sonnet 5.6 for it.
- **The review caught no bug that had bitten.** Its best finding was a failure nobody had hit
  yet, and it gave no false positive to show here.
- **It was one session on one day.** The plan file carried the work through a compaction and a
  resume, which is less than a week away from the code would ask of it.
