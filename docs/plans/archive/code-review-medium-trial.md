# Plan: Trial `/code-review medium` before a standard review   (approved 2026-12-15)

**Status:** done — all three stages, 2026-12-15; revisited 2026-12-22: dropped (see Decisions)

## Goal
Find whether a standard review gains from Claude Code's `/code-review medium` run before
`minnel:code-reviewer`, as a thorough review gains from `/code-review high`, and ship it or park
it on the figures.

Why: `/minnel:premerge` runs `/code-review high` only for a thorough review, the one depth the
reviewer-usability trial covered; there the pair found two script bugs the reviewer alone missed,
at 1.5 to 1.8 times its cost. Minnel's own code is hooks, guards and scripts, which get thorough
reviews, so this trial replays two branches of another Python project that uses Minnel's reviewer
and a Definition of Done. Nothing in that project changes. Each replayed branch is the state its
own review saw, holding a bug that review found and a later `fix` commit repaired:
- an inline-pictures change (8 files, +392/−28), later fixed to check a picture is shown before
  fetching any file;
- an HTML version for plain-text mail (8 files, +68/−22), later fixed to keep spacing in the
  built HTML and build it for any body.

## Out of scope
- `/code-review` for light reviews, and levels other than `medium`.
- Changing the reviewer agent, and anything in the replayed project.

## Models
A suggestion per stage, from what each asks for; these are judgements, not measured runs.
The trial runs all use Sonnet 5.5, as the thorough-review trial did, so the figures compare.
Reviewers keep the model the project's rules give them.

| Stage | Model | Why |
| --- | --- | --- |
| 1 | Sonnet 5.5 | Mechanical replays and reading costs. |
| 2 | Opus 5.5 | Judging which findings are real and whether the pair pays. |
| 3 | Sonnet 5.5 | A settled wording change in a skill and its appendix copy. |

## Stage 1 — Run both arms on both branches   [done 2026-12-15]
- [x] For each branch, a detached scratch worktree at the replayed commit; the review range runs
      from its merge base with that project's main branch.
- [x] Headless (`claude -p --plugin-dir` with a copy of this repo's `plugin/`), Sonnet 5.5,
      effort `medium`, standard depth: the reviewer alone; and `/code-review medium <range>`
      (never `--fix` or `--comment`) followed by the reviewer briefed with its findings.
- [x] Record each run's cost, duration, subagent tokens and findings with their severities. Two
      runs of each arm on the inline-pictures branch; one on the HTML branch, a second only if
      the arms disagree on its known bug. Remove the scratch worktrees afterwards.
- Acceptance: every run's figures and findings in Decisions, with the Claude Code version.

## Stage 2 — Judge the findings and decide   [done 2026-12-15]
- [x] For each finding: real or not, against the branch's code and its later fix; whether each arm
      found each branch's known bug.
- [x] Ship when the pair finds a real bug the reviewer alone misses, on at least one branch, at no
      more than about twice the reviewer alone's cost. Park otherwise, with the figures.
- Acceptance: a decision in Decisions, with the findings behind it.

## Stage 3 — Ship or park   [done 2026-12-15]
- [x] If it ships: `plugin/skills/premerge/SKILL.md` step 6 and Appendix R's copy in
      `docs/appendices/skills-and-commands.md` run `/code-review medium` for a standard review;
      any doc that says only a thorough review runs it changes too (grep the stance); a CHANGELOG
      line; delete the backlog item.
- [ ] If it parks: move the item to Parked with the figures as its reason.
- Acceptance: the Definition of Done's plugin item, the drift check clean on Appendix R,
  `uv run zensical build --strict`, and `/minnel:premerge`.

## Deviations
- 2026-12-15 — Stage 1: plain clones of the project, not worktrees, so its own checkout stayed
  untouched; removed after the runs.
- 2026-12-15 — Stage 1: headless `/code-review medium` printed its findings as JSON in its reply
  and never called ReportFindings, so the first pair runs briefed the reviewer with `null`. Those
  reviewer runs were discarded and re-run with the printed findings; the figures below are the
  re-runs'. In `/minnel:premerge` the findings reach the reviewer as written, so this is a quirk of
  the harness, not of the pair.
- 2026-12-15 — Stage 1: the reviewer's memory carried across the inline-pictures runs: the second
  pair's reviewer read a note the first pair's had written. The reviewer alone wrote no notes.
- 2026-12-15 — Stage 1: in every run the reviewer was refused the Definition of Done's commands
  (tests, lint, types) by the trial's tool list, and said so; both arms alike.
- 2026-12-15 — Stage 1: the arms disagreed on part of the HTML branch's known fix (the quote of a
  plain original), so it had a second run of each arm.
- 2026-12-15 — Stage 3 checks on be5b9b9: `plugin/scripts/tests/all-awks.sh` passed, 410 cases
  under each of awk, mawk and gawk, no skip; `claude plugin validate plugin` and
  `claude plugin validate .` passed (Claude Code 2.1.347); `uv run zensical build --strict` found
  no issues; the consistency hook, drift check included, was clean on every changed file.
- 2026-12-15 — `/minnel:premerge` standard, da9369b..405df9a, the first standard review run as a
  pair: `/code-review medium` ran inline in the desktop session (no separate duration or tokens)
  and raised two nits; the reviewer (effort `medium`, model inherited) took 55 s and 44,384
  tokens. No Critical. One Warning, `/code-review`'s first nit raised: step 6's only example
  reads `/code-review high`, in the skill and Appendix R's copy. The reviewer rejected the second
  nit (the docs tie the background subagent to the terminal, not the level).
- 2026-12-15 — The Warning fixed in f27e67c with the reviewer's wording verbatim, so no re-run
  is due. Checks on f27e67c: all-awks passed, 410 cases under each of awk, mawk and gawk, no
  skip; both `claude plugin validate` runs passed; `uv run zensical build --strict` found no
  issues; the consistency hook, drift check included, was clean on both changed files.
- 2026-12-15 — Stage 3: the park step was skipped, since the trial shipped.

## Decisions
- 2026-12-15 — Stage 1 figures, Claude Code 2.1.347, Sonnet 5.5 throughout, user settings kept.
  Cost is each headless session's `total_cost_usd`; a pair's is `/code-review`'s plus the
  reviewer's. Tokens: the reviewer's Agent result `totalTokens`; for `/code-review`, its
  subagent's last context.

  | Run | Arm | Cost | Duration | Tokens |
  | --- | --- | --- | --- | --- |
  | Pictures 1 | alone | $0.31 | 44 s | 32,778 |
  | Pictures 2 | alone | $0.22 | 35 s | 35,012 |
  | Pictures 1 | pair | $0.25 + $0.33 = $0.58 | 33 s + 57 s | 73,652 + 44,363 |
  | Pictures 2 | pair | $0.13 + $0.35 = $0.49 | 25 s + 65 s | 71,570 + 42,747 |
  | HTML 1 | alone | $0.27 | 32 s | 29,632 |
  | HTML 2 | alone | $0.28 | 57 s | 40,196 |
  | HTML 1 | pair | $0.24 + $0.27 = $0.51 | 37 s + 38 s | 82,585 + 28,728 |
  | HTML 2 | pair | $0.25 + $0.28 = $0.53 | 25 s + 43 s | 77,847 + 30,684 |

  The pair costs 1.99 times the reviewer alone on the pictures branch ($0.53 against $0.27 on
  average) and 1.87 times on the HTML branch ($0.52 against $0.28).
- 2026-12-15 — Stage 1 findings, as the reviewer rated them in its report (`/code-review`'s own
  severity in brackets, "imp." for important). Each later fix repaired several things; the table
  marks which each run found.

  | Later-fixed item | Alone 1 | Alone 2 | Pair 1 | Pair 2 |
  | --- | --- | --- | --- | --- |
  | Pictures: files fetched before checking `html_body` shows them | – | – | – | – |
  | Pictures: no test of the 10 MB limit with a picture and quote | – | – | Suggestion | Suggestion |
  | Pictures: `update_draft`'s refusal of pictures undocumented | – | – | – | – |
  | Pictures: `SECURITY.md` line unwrapped | Warning | Warning | Suggestion | Suggestion |
  | HTML: spacing collapses in the built HTML | Warning | Warning | Warning (imp.) | Warning (imp.) |
  | HTML: a plain original quoted as `>` lines, not a blockquote | – | – | Suggestion (nit) | – |
  | HTML: an empty body gets no HTML version | – | noted, held fine | – | noted, held fine |
  | HTML: ADR 0005 still says a draft is rebuilt as plain text | – | Suggestion | – | – |

  Other findings. Alone: on pictures, SVG accepted as a picture (Suggestion, run 2) and a comment
  wanted on why the pre-signature HTML is checked (both); on HTML, the change has no changelog
  line (run 2, Suggestion), CRLF half handled (run 1), and the cause of the wrapping unconfirmed
  live (both). Pair: on pictures, `/code-review` raised SVG, check order, a bracketed Content-ID
  and `exclude_defaults` dropping a future default (all nits); the reviewer rejected the first
  three and kept the last, and added a quoted original's unmatched `cid:attN` (run 1, carried to
  run 2 through memory). On HTML, `/code-review` raised the missing changelog line in both runs
  (the reviewer: Warning, then Suggestion), pictures dropped without `html_body` and CRLF; the
  reviewer rejected an undercount in `_within_limit`. The missing changelog line is real: the
  project's main branch still has none for the change.
- 2026-12-15 — Stage 2: ship, approved by the maintainer. The criterion is met, narrowly: the
  pair found a real defect the reviewer alone missed (a plain original quoted as `>` lines, which
  the later fix repaired) in one of four pair runs, at 1.87 to 1.99 times the reviewer alone's
  cost. It also raised a missing test the later fix added in both pictures runs, where the
  reviewer alone raised it in neither, and the reviewer alone caught stale ADR wording once that
  the pair missed. Neither arm found the pictures branch's main bug. Marginal: a later retro may
  revisit it with the next standard reviews' figures.
- 2026-12-22 — Revisit on Sonnet 5.6, which the Stage 2 decision left open. The same two
  branches, replayed headless on Claude Code 2.1.354 with Sonnet 5.6 at effort `medium`, user
  settings kept. Each run had a fresh clone, so no reviewer memory carried over. One run of each
  arm on the pictures branch, and two on the HTML branch, where the arms disagreed in the first.
  The trial's prompts weren't kept, so these were written again. `/code-review medium` ran inline
  in its session and called ReportFindings, and the reviewer was briefed with those findings.
  Cost and tokens are measured as in Stage 1; `/code-review` used no subagent, so only the
  reviewer has a token count.

  | Run | Arm | Cost | Duration | Reviewer tokens |
  | --- | --- | --- | --- | --- |
  | Pictures 1 | alone | $0.41 | 68 s | 57,148 |
  | Pictures 1 | pair | $0.43 + $0.39 = $0.82 | 45 s + 66 s | 52,205 |
  | HTML 1 | alone | $0.44 | 68 s | 67,040 |
  | HTML 1 | pair | $0.42 + $0.41 = $0.83 | 37 s + 61 s | 58,989 |
  | HTML 2 | alone | $0.41 | 59 s | 66,047 |
  | HTML 2 | pair | $0.42 + $0.48 = $0.90 | 39 s + 76 s | 76,573 |

  The pair costs 2.00 times the reviewer alone on the pictures branch and 2.03 times on the HTML
  branch ($0.87 against $0.43 on average). On Sonnet 5.5 the ratios were 1.99 and 1.87. The
  reviewer alone costs about 1.5 times what it did there.

  | Later-fixed item | Alone 1 | Alone 2 | Pair 1 | Pair 2 |
  | --- | --- | --- | --- | --- |
  | Pictures: files fetched before checking `html_body` shows them | – | not run | – | not run |
  | Pictures: no test of the 10 MB limit with a picture and quote | Warning | not run | Warning | not run |
  | Pictures: `update_draft`'s refusal of pictures undocumented | Suggestion | not run | Suggestion (nit) | not run |
  | Pictures: `SECURITY.md` line unwrapped | Suggestion | not run | Suggestion (nit) | not run |
  | HTML: spacing collapses in the built HTML | Warning | Warning | Warning (imp.) | Warning (imp.) |
  | HTML: a plain original quoted as `>` lines, not a blockquote | Suggestion | – | – | – |
  | HTML: an empty body gets no HTML version | – | Warning | Warning (imp.) | Warning (imp.) |
  | HTML: ADR 0005 still says a draft is rebuilt as plain text | Suggestion | Suggestion | – | Suggestion |

  Of twelve chances at a later-fixed item, the reviewer alone took nine and the pair eight. The
  pair raised the empty body in both HTML runs, the reviewer alone in one. The reviewer alone
  raised the `>` quote once and the pair never. Neither arm found the pictures branch's main bug,
  as on Sonnet 5.5.

  Other findings. On pictures, both arms raised a `cid:attN` with no inline picture behind it
  (alone a Suggestion, the pair a Warning), the `attN` clash in a quoting reply, and a "shown"
  check that passes any image type, a comment and `data-src`; the pair's reviewer rated SVG a
  Warning, as `/code-review` had rated it important. On HTML, `/code-review` raised an undercount
  in `_within_limit` in both runs, which the reviewer kept as a Suggestion, and the reviewer
  alone raised it in run 2; the later fix removed it by always building the quoted HTML.
  `/code-review` raised the missing changelog line in both runs and the reviewer rejected it both
  times, under that project's rule for changes before a first release. Every reviewer run was
  refused the Definition of Done's commands by the tool list, and said so.
- 2026-12-22 — Revisit decision: drop, by the maintainer. Across both trials the pair costs about
  twice the reviewer alone, and on Sonnet 5.6 it found no more of the later-fixed items. A
  standard review runs the reviewer alone again; a thorough one keeps `/code-review high`.

## Corrections
- 2026-12-15 — retro: 0 escaped of 1 fix since e910ec2; f27e67c came from its branch's review
- 2026-12-15 — The trial harness read `/code-review`'s findings from ReportFindings, which a `-p`
  run doesn't call, so the first pair runs briefed the reviewer with `null`; their reviewer halves
  were re-run.
- 2026-12-15 — retro after 0.21.1: 1 escaped of 3 fixes since e910ec2; 1427694 repairs 2214645
  (released in v0.6.0), and 146393a came from its branch's review
- 2026-12-15 — Line lengths were measured with plain awk, which counts an em-dash as three
  columns, so lines the hook's check passes were reported as over 100.
- 2026-12-15 — retro after 0.21.2: 3 escaped of 7 fixes since e910ec2; 1427694 repairs 2214645
  (released in v0.6.0), 2bd722e repairs 5f6a14f (v0.17.0), and da08c7d repairs ff920cd (v0.5.0)
  and 3d2c767 (v0.13.0); f27e67c, 146393a, f51d9f8 and 40e50ad came from their branches' reviews
- 2026-12-15 — The retro change's example `retro:` line gave its window backwards (since
  3ebf668, up to daf5b3f), though daf5b3f comes first; the review's re-run caught it.
- 2026-12-15 — A retro line said 2214645 first shipped in v0.10.0, read from the first line of
  `git tag --contains`, which sorts tags as text; `git describe --contains` gives v0.6.0. The
  review caught it.
