---
name: feedback-plugin-review
description: How to review the Minnel plugin (plugin/, .claude-plugin/) and the consistency hook's drift check that pins it to the appendices — test by mutation, not by reading
metadata:
  type: feedback
---

The plugin's artefacts are pinned to the appendices by the drift check in
`.claude/hooks/docs-consistency.sh` (see [[project-plugin-minnel]],
[[feedback-hook-script-review]]). The DoD's Plugin and hook-safety items list the commands to run
and the quoting rule; this file covers how to probe the drift check and the packaging around the
scripts. Probes for the guards are in [[feedback-guard-review]], for the other plugin scripts in
[[feedback-plugin-scripts-review]], and for the Appendix Q hook in [[feedback-commit-msg-review]].

- **Mutation-test the drift check in a scratch copy, never by reading the awk.** Extract the branch
  with `git archive` into a fresh `mktemp -d` folder, `git init` there so the check-ignore gate
  works, mutate one side, and pipe a synthetic payload into the hook under `dash` with
  `CLAUDE_PROJECT_DIR` set to the copy; expect exit 2. Cases: an extra frontmatter key on the plugin
  side, a body line on either side, a key added after B's `hooks:` block, a blank line inside that
  block (must stay 0), a skill outside `CLAUDE_RUN_SKILLS` losing `disable-model-invocation: true`.
  To run the hook's own suite on a mutant, use `git clone --no-hardlinks` into the scratchpad and
  `MINNEL_HOOK=<mutant>`: the suite copies the paired files with `git ls-files`, so an archive
  extract has none. On 2026-12-30 its drift cases pinned only the Appendix J row: a normaliser
  put back on the K to R rows, or a deleted R row, passed all 96 cases. The fix for that
  finding gave each ritual's row a case (108 in all), and both mutants now fail.
- **Normalisers should be one-sided and deny-list shaped.** One that keeps only allow-listed
  fields, or runs on both sides, hides drift. Ask which side a new one runs on and what it would
  hide. The plugin-side settings normaliser is marker-bounded: code between the markers is
  invisible to the drift check, so read that block by eye.
- **Hard-coded skill lists drift.** Prefer a glob over `plugin/skills/*/SKILL.md`, and check "every
  plugin skill" wording against what a loop covers. Since the 0.13.0 branch (2026-12-02) the
  every-skill check skips the skills named in `CLAUDE_RUN_SKILLS` (`accept`, `doctor` and
  `premerge` as of 2026-12-22, which Claude may run; doctor isn't in §10, so prose saying "the ones
  §10 lets Claude run" or "except `/accept`" under-counts): check that list against skills and
  rituals (§10), `docs/plugin.md`, the changelog line and the skills' frontmatter, and that a skill
  left off it still fails when it loses the key.
- **Guards CI (`.github/workflows/guards.yml`).** Read the job logs (`gh run view --job <id> --log`),
  not the tick: the awk check step should print `mawk …` / `GNU Awk …` and the tests 0 `FAIL`.
  Older mawk (20200120) is untested, and lacks `{n,m}` and `[[:class:]]`; re-grep for them if the
  awk changes. Matrix values reach `run:` only through `env:`.
- **Packaging script (`scripts/package.sh`).** Test in a `git archive` copy: an ignored file in
  `plugin/` (`.env`) and an absolute symlink out of the repo (`cp -R` keeps it, `zip -r` follows
  it). Check `CDPATH= cd`, that a failed validate stops the build, that the version can't hold `/`,
  and that a `git archive | tar -x` pipeline isn't hiding a failure (no pipefail in POSIX sh; bsdtar
  exits 0 on empty input; prefer `git archive -o`). A `--dev` build from HEAD drops uncommitted
  edits; the script should say so at run time.
- **Validator warnings.** Since 0.4.0, `claude plugin validate` passes clean on `plugin` and `.`, so
  any warning on a branch is new; the DoD allows only warnings `main` also gives (diff against a
  `git archive origin/main` extraction, ignoring its README-missing warning).
- **Version-gated claims:** check Claude Code's own CHANGELOG (see [[reference-docs-fetch]]), not
  the validator's hint; slash-command and CLI forms land in different versions.

**Why:** the plugin's correctness lives in shell and awk that prose review misses; the defects
found so far (normalisers hiding drift, guard path escapes, unquoted plugin root) were only
visible by executing edge cases.
**How to apply:** any diff touching `plugin/`, `.claude-plugin/`, the drift check, a paired
appendix, or `.github/workflows/guards.yml`.
