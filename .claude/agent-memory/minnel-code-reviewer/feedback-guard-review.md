---
name: feedback-guard-review
description: Probes for the plugin's guards — tests-dir-guard path and symlink escapes, git-guard decisions, the bash guard's hook-skipping rule and the command segmenter
metadata:
  type: feedback
---

Split from [[feedback-plugin-review]] on 2026-12-02. Prose carriers of each guard are listed in
`.claude/rules/guard-changes.md`. When that rule gains a carrier, read the carrier against what
the rule says it holds. Stance prose that a guard change leaves behind:
[[feedback-guard-stance-defects]].

- **`tests-dir-guard.sh` path escapes:** `..` mid-path, trailing `/..`, a path outside the project
  containing `tests/`, a sibling prefix (`/proj2/...` with project `/proj`). Pin them in
  `plugin/scripts/tests/guards.sh`. Each allowed directory has a pass case. Since the 0.27.0
  branch (2026-12-29) a folder ending in `Tests` and a file named as a Go, Python, JS or TS test
  pass too, and `TESTS/` is the block case. The name is matched on `${REL##*/}`, since `*` crosses
  `/`. Prose saying `*.test.*` is wider than the glob: `a.test.helper.ts` is blocked. Loosen every
  arm, front and back, not a sample: at 9c666c8 eight such mutants survived (`*test_*.py`, which
  lets `contest_a.py` in, `conftest.py*`, `*.test.*[jt]sx`). The suite drops the block message, so
  a reworded one needs a new live run. Five cases cover a project in a subfolder (812e68d); a test
  elsewhere in its repository passes, which no case pins and the backlog lists. Worktree shape
  (0.12.0, 2026-12-02): it walks up to the nearest existing dir, compares `--git-common-dir` with
  `CLAUDE_PROJECT_DIR`'s and rebuilds REL from `git -C "$DIR" rev-parse --show-prefix`. Git
  resolves `..` physically, so a raw `..` in the given path is rejected before git runs (the
  `src/link/../x.py` case is pinned). Since the 0.13.0 branch, when the file's checkout isn't the
  project's repository, the nearest existing dir must resolve (`cd -P`, `pwd -P`) inside the
  project: a `tests/` symlink to another repo, to an outside folder, and out of a project without
  git are pinned blocks.
- **Git guard decisions (allow/ask/block).** A test must tell exit 0 *with* "ask" JSON from a
  plain 0. Cases: `git commit -a`/`-am`/`--all` and clusters where `a` isn't first (`-qam`),
  global options before the subcommand (`git -C dir push`, `-c k=v`, `--no-pager`), mixed-case and
  empty settings, a commit-then-push chain under each setting. `guards.sh` inherits the caller's
  environment, so an exported `MINNEL_GIT_GUARD_*` skews its default cases unless it unsets them.
- **When the guards change**, check each pattern still has a way to fire (`DROP TABLE` lives in an
  argument; `git push` also runs via `sudo`, `xargs`, `find -exec`, `/usr/bin/git`, `\git`), that the tests pin the
  accepted misses as documented passes, and that a flag check stops at `;`, `&&`, `|`.
- **The bash guard's hook-skipping rule (shipped in 0.9.0, 2026-11-25).**
  ` --no-veri(fy?)?( |$)` on any `git` segment, plus a `git commit` `-n` cluster with a
  value-letter exclusion class (each letter has a pass case). How to map what git accepts, and
  the `--no-v` trap, are in `guard-changes.md`. `--no-veri` is shortest for commit, push and
  rebase; merge/pull take only the full form (git 2.54). Accepted false positive: `git show-ref --no-verify`,
  which is not about hooks. Accepted misses: `git am -n` and `git am --no-v` to `--no-ver` (am
  skips applypatch hooks, not commit-msg), a quoted flag (`'--no-verify'` becomes Q), `HUSKY=0`
  and other env switches (VAR=value is dropped), `-c core.hooksPath=`.
- **The segmenter (`plugin/scripts/command-segments.awk`).** Both guards match on its output, so a
  shape it mis-splits is a silent miss. Probe with `printf '%s\n' "$cmd" | awk -f …` from a scratch
  script built with the Write tool (spell `git` via a variable), and compare against `main`'s
  verdict. Since 2026-12-15 (branch claude/drop-rm-guard) the bash guard has no `rm` rule and the
  wrapper skip looks for `git` only, so probe with `git push -f`. Shapes: keywords before a command
  (`do git push`, `! git push`); a `#` comment holding an
  apostrophe; `"$(git push)"` and backticks in double quotes; Claude's commit form
  `git commit -m "$(cat <<'EOF' … EOF )" && git push`; `$((1<<2))`, `$((1<<n))` and `(( x <<= n ))`;
  `case … in a) …` inside `"$(...)"`; `/usr/bin/sudo`; a missing awk file (the guard must block,
  per the plugin doc). Run real commit messages through the commit form: only `DROP TABLE`
  mentions should block. Quoted text accumulates char by char (quadratic on BSD awk).

**Why:** a guard's misses and false positives show only when edge cases are executed.
**How to apply:** any diff touching `plugin/scripts/*-guard.sh`, `command-segments.awk` or their
`guards.sh` cases.
