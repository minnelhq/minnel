#!/bin/sh
# Checks .claude/hooks/docs-consistency.sh: the eight checks through the hook's JSON input, the
# --changed <base> report, and a run by hand with nothing to check. Every case works on
# throwaway repositories; the real one is only copied from, for the drift check's paired files.
# Run from anywhere: .claude/hooks/tests/docs-consistency.sh
# MINNEL_HOOK=<path> runs the suite on another copy of the hook.
SRC=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd -P) || exit 1
HOOK=${MINNEL_HOOK:-$SRC/.claude/hooks/docs-consistency.sh}
case "$HOOK" in /*) ;; *) HOOK=$PWD/$HOOK ;; esac
# Under $TMPDIR, named in the template because macOS's mktemp ignores it otherwise.
tmp=$(t=${TMPDIR:-/tmp}; mktemp -d "${t%/}/minnel-test.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT; trap 'exit 143' TERM
# The physical path: git reports it, and the hook compares it with the path it is given.
tmp=$(CDPATH= cd -- "$tmp" && pwd -P) || exit 1
GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1; export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM
GIT_CEILING_DIRECTORIES=$tmp; export GIT_CEILING_DIRECTORIES
unset CLAUDE_PROJECT_DIR
fail=0
TODAY=$(date +%Y-%m-%d)
OUT=$tmp/out ERR=$tmp/err

pass() { echo "ok   $1"; }
flunk() { # label, reason; then the captured output, for the first few lines
  echo "FAIL $1: $2"; fail=1
}
is() { # label, expected exit status (compares with $got)
  if [ "$got" = "$2" ]; then pass "$1"; else flunk "$1" "want exit $2, got $got"; fi
}
has() { # label, file, fixed string
  if grep -qF -- "$3" "$2"; then pass "$1"; else flunk "$1" "no '$3' in the output"; fi
}
lacks() { # label, file, fixed string; the file must hold something, or nothing was shown
  if [ -s "$2" ] && ! grep -qF -- "$3" "$2"; then pass "$1"
  else flunk "$1" "no output, or '$3' in it"; fi
}

put() { # file, then one argument a line
  f=$1; shift
  mkdir -p "$(dirname -- "$f")" && printf '%s\n' "$@" > "$f"
}
long_line() { awk 'BEGIN { for (i = 0; i < 101; i++) printf "x"; print "" }'; }
new_repo() { # folder; cd into it, on branch main
  mkdir -p "$1" && cd "$1" && git init -q && git symbolic-ref HEAD refs/heads/main || exit 1
  git config user.name t; git config user.email t@example.invalid
  git config commit.gpgsign false
}
commit() { git add -A && git commit -q -m "${1:-change}" || exit 1; }
skeleton() { # the headings references resolve against, and the ignore rules
  put .gitignore 'docs/scratch/' '.claude/worktrees/'
  put docs/methodology.md '# Method' '' '## 1. Start' '' 'See §1 and Appendix A.'
  put docs/appendices/a.md '# Appendices' '' '## Appendix A' '' 'Text.'
}

# ---------------------------------------------------------------------------------------------
# Part A: the hook as it runs after an edit, with the edited file named in JSON on stdin.
a=$tmp/a; new_repo "$a"; skeleton; commit start

hook() { # project dir, file; sets got, fills OUT and ERR
  jq -n --arg f "$2" '{tool_input: {file_path: $f}}' |
    CLAUDE_PROJECT_DIR=$1 "$HOOK" >"$OUT" 2>"$ERR"; got=$?
}
finds() { # label, path under $a, finding text, then the file's lines
  label=$1 rel=$2 want=$3; shift 3
  put "$a/$rel" "$@"
  hook "$a" "$a/$rel"
  if [ "$got" = 2 ] && grep -qF -- "$want" "$ERR" && [ ! -s "$OUT" ]; then pass "$label"
  else flunk "$label" "want exit 2 and '$want' on stderr, got $got: $(head -n 3 "$ERR")"; fi
}
silent() { # label (uses got, OUT, ERR)
  if [ "$got" = 0 ] && [ ! -s "$OUT" ] && [ ! -s "$ERR" ]; then pass "$1"
  else flunk "$1" "want exit 0 and no output, got $got: $(head -n 3 "$ERR")"; fi
}

finds 'A cross-reference: a section that does not exist' docs/xref.md \
  'dangling reference §9' 'See §9.'
finds 'A spelling: a US spelling' docs/spelling.md "US spelling 'color'" 'The color.'
finds 'A repo-link: a link to a missing file' docs/link.md \
  "broken link 'missing.md'" '[x](missing.md)'
finds 'A date-format: a slashed date' docs/date.md "non-ISO date '25/11/2026'" 'On 25/11/2026.'
finds 'A last-updated: an old date on an edited doc' docs/stale.md \
  "stale 'Last updated 2020-01-01'" 'Last updated 2020-01-01'
finds 'A line-length: a 101-column line in README.md' README.md '101-column line' "$(long_line)"
finds 'A ignored-path: an ignored path named in CLAUDE.md' CLAUDE.md \
  'gitignored path named: docs/scratch/note.md' 'See docs/scratch/note.md.'

put "$a/docs/clean.md" '# Clean' '' "Last updated $TODAY" '' 'See §1, Appendix A and [m](methodology.md).'
hook "$a" "$a/docs/clean.md"; silent 'A a clean file says nothing'
put "$a/docs/scratch/private.md" 'The color.'
hook "$a" "$a/docs/scratch/private.md"; silent 'A a gitignored file is skipped'
put "$a/src/other.md" 'The color.'
hook "$a" "$a/src/other.md"; silent 'A an out-of-scope file is skipped'
printf '{}' | CLAUDE_PROJECT_DIR=$a "$HOOK" >"$OUT" 2>"$ERR"; got=$?
silent 'A input naming no file says nothing'
put "$a/docs/stale.md" 'Last updated 2020-01-01'
(REPORT=1 TODAY=2020-01-01; export REPORT TODAY; hook "$a" "$a/docs/stale.md"; exit "$got"); got=$?
is 'A variables named as the script names its own change nothing' 2

# A linked worktree, with CLAUDE_PROJECT_DIR naming the main checkout.
git -C "$a" worktree add -q "$a/.claude/worktrees/wt" -b wt || exit 1
put "$a/.claude/worktrees/wt/docs/inwt.md" 'The color.'
hook "$a" "$a/.claude/worktrees/wt/docs/inwt.md"
is 'A worktree: a file in it is checked against it' 2
has 'A worktree: the path is relative to the worktree' "$ERR" 'issues in docs/inwt.md:'

# Drift needs every paired file, so copy the tracked ones (and nothing private) from the repo.
d=$tmp/drift; new_repo "$d"
(cd "$SRC" && git ls-files -z plugin templates docs | tar -cf - --null -T -) | tar -xf - || exit 1
commit start; git checkout -q -b topic
hook "$d" "$d/plugin/skills/plan/SKILL.md"; silent 'A drift: the copied pairs match'
# An appendix copy lacks a frontmatter key the plugin's file has: each ritual's row on its
# own, and for Appendix J each key on its own.
for row in 'J|name: plan' 'J|argument-hint: "<task>"' 'K|name: accept' 'L|name: retro' \
  'M|name: release' 'N|name: wrap' 'P|name: triage' 'R|name: premerge'; do
  letter=${row%%|*}; line=${row#*|}; key=${line%%:*}
  grep -vxF -- "$line" "$d/docs/appendices/skills.md" > "$tmp/skills.md" &&
    mv "$tmp/skills.md" "$d/docs/appendices/skills.md" || exit 1
  hook "$d" "$d/docs/appendices/skills.md"
  is "A drift: Appendix $letter's copy without $key: is a finding" 2
  has "A drift: the missing $key: finding names Appendix $letter" "$ERR" "drift: Appendix $letter"
  git -C "$d" checkout -q -- docs/appendices/skills.md || exit 1
done
echo 'An extra line.' >> "$d/plugin/skills/plan/SKILL.md"
hook "$d" "$d/plugin/skills/plan/SKILL.md"
is 'A drift: a changed plugin copy is a finding' 2
has 'A drift: the finding names the pair' "$ERR" 'drift: Appendix J'

# ---------------------------------------------------------------------------------------------
# Part B: --changed <base>, run from inside a repository with no input.
changed() { # folder, then the arguments after --changed; sets got, fills OUT and ERR
  dir=$1; shift
  (cd "$dir" && "$HOOK" --changed "$@" </dev/null) >"$OUT" 2>"$ERR"; got=$?
}
row() { # report, path: the report lines for that path
  awk -v p="$2" 'index($0, "ok    " p ": ") == 1 || index($0, "FAIL  " p ": ") == 1 ||
    index($0, "none  " p ": ") == 1' "$1"
}
names() { tr ',' '\n' | sed 's/^ *//; s/ *$//' | sort | tr '\n' ' '; }
verdict() { # label, report, ok|FAIL, path, comma-separated checks (in any order)
  r=$(row "$2" "$4")
  case "$3" in ok) head="ok    $4: " ;; *) head="FAIL  $4: " ;; esac
  case "$r" in
    "$head"*)
      if [ "$(printf '%s\n' "${r#"$head"}" | names)" = "$(printf '%s\n' "$5" | names)" ]
      then pass "$1"; else flunk "$1" "want checks '$5', got '$r'"; fi ;;
    *) flunk "$1" "want '$head...', got '${r:-no line}'" ;;
  esac
}
finding() { # label, report, path, text: among the indented lines under the path's FAIL line
  if awk -v p="FAIL  $3: " 'index($0, p) == 1 { on = 1; next } !/^  / { on = 0 } on' "$2" |
    grep -qF -- "$4"; then pass "$1"
  else flunk "$1" "no '$4' under 'FAIL  $3:'"; fi
}
last() { # label, report, expected last line
  l=$(tail -n 1 "$2")
  if [ "$l" = "$3" ]; then pass "$1"; else flunk "$1" "last line '$l'"; fi
}

DOC='cross-reference, spelling, repo-link, date-format, last-updated, ignored-path'
b=$tmp/b; new_repo "$b"; skeleton
put README.md '# Readme'
put LICENSE 'Licence.'
put docs/unchanged.md 'The color.'
put docs/gone-committed.md 'Gone.'
put docs/gone-uncommitted.md 'Gone.'
commit start
git checkout -q -b topic
# Committed on the branch.
echo 'More.' >> docs/methodology.md
put docs/backlog.md '# Backlog'
put docs/plans/live.md "$(long_line)"
put docs/plans/archive/old.md "$(long_line)"
put .claude/rules/rule.md 'The color.'
echo 'More.' >> LICENSE
put 'docs/with space.md' 'The color.'
put 'docs/café.md' 'Coffee.'
put docs/committed.md 'The color.'
git rm -q docs/gone-committed.md
commit work
# The base branch moves on after the fork.
git checkout -q main; put docs/onmain.md 'The color.'; commit 'on main'; git checkout -q topic
# Staged, unstaged, untracked and ignored.
put docs/staged.md 'The color.'; git add docs/staged.md
long_line >> README.md
echo 'Again.' >> docs/methodology.md
put docs/untracked.md '[x](missing.md)'
put docs/scratch/private.md 'The color.'
rm docs/gone-uncommitted.md
ln -s no-such-target docs/dangling.md

changed "$b" main
cp "$OUT" "$tmp/b.out"; R=$tmp/b.out
is 'B findings exit 1' 1
verdict 'B a clean doc names its checks, not line-length' "$R" ok docs/methodology.md "$DOC"
verdict 'B the backlog lists line-length, not drift' "$R" ok docs/backlog.md "$DOC, line-length"
verdict 'B a live plan: line-length and ignored-path' "$R" FAIL docs/plans/live.md \
  'line-length, ignored-path'
verdict 'B an archived plan: ignored-path only' "$R" ok docs/plans/archive/old.md ignored-path
verdict 'B a file under .claude/: ignored-path only' "$R" ok .claude/rules/rule.md ignored-path
verdict 'B a non-ASCII path is read' "$R" ok 'docs/café.md' "$DOC"
verdict 'B a path with a space is read' "$R" FAIL 'docs/with space.md' "$DOC"
verdict 'B a committed bad line' "$R" FAIL docs/committed.md "$DOC"
verdict 'B a staged bad line' "$R" FAIL docs/staged.md "$DOC"
verdict 'B an unstaged bad line' "$R" FAIL README.md "$DOC, line-length"
verdict 'B an untracked bad line' "$R" FAIL docs/untracked.md "$DOC"
finding 'B the committed finding follows its line' "$R" docs/committed.md "US spelling 'color'"
finding 'B the staged finding follows its line' "$R" docs/staged.md "US spelling 'color'"
finding 'B the unstaged finding follows its line' "$R" README.md '101-column line'
finding 'B the untracked finding follows its line' "$R" docs/untracked.md "broken link 'missing.md'"
finding 'B the finding for a path with a space' "$R" 'docs/with space.md' "US spelling 'color'"
finding 'B the live plan finding' "$R" docs/plans/live.md '101-column line'
has 'B a file no check covers' "$R" 'none  LICENSE: no check covers it'
has 'B a dangling symlink is covered by no check' "$R" 'none  docs/dangling.md: no check covers it'
lacks 'B a change only on the base branch is not read' "$R" docs/onmain.md
lacks 'B an unchanged file is not read' "$R" docs/unchanged.md
lacks 'B an ignored file is not read' "$R" private.md
if [ "$(row "$R" docs/methodology.md | wc -l | tr -d ' ')" = 1 ]; then
  pass 'B a file both committed and edited is reported once'
else flunk 'B a file both committed and edited is reported once' 'not exactly one line'; fi
last 'B the counts' "$R" \
  'docs-consistency: read 13 files: 5 ok, 6 with findings, 2 covered by no check; 2 deleted, not read'
changed "$b/docs/plans" main
if [ "$got" = 1 ] && [ -s "$R" ] && cmp -s "$R" "$OUT"; then
  pass 'B the same report from a subfolder'
else flunk 'B the same report from a subfolder' "exit $got, or the report differs"; fi

(ran=other; export ran; cd "$b" && "$HOOK" --changed main </dev/null) >"$OUT" 2>"$ERR"
if [ -s "$R" ] && cmp -s "$R" "$OUT"; then pass 'B a check named in the environment is not reported'
else flunk 'B a check named in the environment is not reported' 'the report differs'; fi

# Paths git reports in ways of its own: a rename, a file untracked but kept, a non-ASCII name
# not yet added, and a name that is also a pattern matching its neighbour.
e=$tmp/e; new_repo "$e"; skeleton
put docs/old.md 'One line.' 'Two lines.' 'Three lines.' 'Four lines.'
put docs/kept.md 'Kept.'
commit start; git checkout -q -b topic
dated() { # date, file: commit the file, dated that day
  put "$2" "Last updated $1"
  GIT_AUTHOR_DATE="$1T12:00:00 +0000" GIT_COMMITTER_DATE="$1T12:00:00 +0000" commit dated
}
dated 2020-03-04 'docs/[x].md'; dated 2020-05-06 docs/x.md
echo 'Edited.' >> docs/x.md
git mv docs/old.md docs/new.md; git rm -q --cached docs/kept.md
put 'docs/naïve.md' 'Fine.'
changed "$e" main
verdict 'B a renamed file is read at its new path' "$OUT" ok docs/new.md "$DOC"
verdict 'B a file untracked but kept is read' "$OUT" ok docs/kept.md "$DOC"
verdict 'B an untracked non-ASCII path is read' "$OUT" ok 'docs/naïve.md' "$DOC"
verdict "B a name like a pattern keeps its own date" "$OUT" ok 'docs/[x].md' "$DOC"
last 'B a rename counts its old path as deleted, a kept file does not' "$OUT" \
  'docs-consistency: read 5 files: 4 ok, 1 with findings, 0 covered by no check; 1 deleted, not read'

# The drift fixture from Part A holds one uncommitted change to a plugin skill. The text file
# is in a folder the drift check watches, but no finding is ever shown for one.
put "$d/docs/appendices/note.txt" 'Text.'
changed "$d" main
is 'B drift: exit 1' 1
verdict 'B drift: a plugin file lists drift and ignored-path' "$OUT" FAIL \
  plugin/skills/plan/SKILL.md 'drift, ignored-path'
finding 'B drift: the finding follows its line' "$OUT" plugin/skills/plan/SKILL.md 'drift: Appendix J'
has 'B a file out of scope names no check that ran on the way' "$OUT" 'none  docs/appendices/note.txt: '

# A deleted file leaves nothing to read, but losing half of a pair is drift.
cd "$d" || exit 1
git checkout -q -- plugin; rm docs/appendices/note.txt; git checkout -q -b deleted
git rm -q plugin/skills/wrap/SKILL.md; git rm -q docs/index.md; commit deleted
changed "$d" main
is 'B a deleted half of a pair: exit 1' 1
verdict 'B a deleted half of a pair gets the drift check' "$OUT" FAIL plugin/skills/wrap/SKILL.md drift
finding 'B a deleted half of a pair: the finding' "$OUT" plugin/skills/wrap/SKILL.md \
  'drift: Appendix N — missing'
last 'B a deleted half of a pair is counted as read, another file is not' "$OUT" \
  'docs-consistency: read 1 files: 0 ok, 1 with findings, 0 covered by no check; 1 deleted, not read'
git checkout -q -b unpaired main; git rm -q plugin/README.md; commit deleted
changed "$d" main
is 'B a deleted plugin file outside the pairs: exit 0' 0
verdict 'B a deleted plugin file outside the pairs is ok' "$OUT" ok plugin/README.md drift
git checkout -q -b sources main; git rm -q docs/appendices/hooks.md templates/*.md; commit deleted
changed "$d" main
for f in docs/appendices/hooks.md templates/CLAUDE.template.md templates/architecture.template.md; do
  verdict "B a deleted source of a pair gets the drift check: $f" "$OUT" FAIL "$f" drift
done
git checkout -q -b noplugin main; git rm -q -r plugin; put docs/appendices/new.md 'Fine.'; commit deleted
changed "$d" main
is 'B the whole plugin deleted: nothing to compare' 0
has 'B the whole plugin deleted: no check covers it' "$OUT" 'none  plugin/README.md: '
verdict 'B no plugin folder: an appendix gets no drift check' "$OUT" ok docs/appendices/new.md "$DOC"

# A clean branch, then no changes at all.
c=$tmp/c; new_repo "$c"; skeleton; commit start
changed "$c" main
is 'B no changed files: exit 0' 0
has 'B no changed files: read 0 files' "$OUT" 'read 0 files'
put docs/new.md 'Fine.'
changed "$c" main
is 'B a clean change: exit 0' 0
verdict 'B a clean change: reported ok' "$OUT" ok docs/new.md "$DOC"
last 'B a clean change: the counts' "$OUT" \
  'docs-consistency: read 1 files: 1 ok, 0 with findings, 0 covered by no check; 0 deleted, not read'

# "Last updated": today for uncommitted edits, else the last commit's author date.
u=$tmp/u; new_repo "$u"; skeleton; commit start; git checkout -q -b topic
on() { # author date, committer date: commit everything
  GIT_AUTHOR_DATE="$1T12:00:00 +0000" GIT_COMMITTER_DATE="$2T12:00:00 +0000" commit dated
}
put docs/dated.md 'Last updated 2020-03-04'
put docs/early.md 'Last updated 2020-03-01'
on 2020-03-04 2020-03-04
put docs/rebased.md 'Last updated 2020-03-04'
on 2020-03-04 2020-05-06
changed "$u" main
verdict 'B last-updated: dated the day it was committed' "$OUT" ok docs/dated.md "$DOC"
verdict 'B last-updated: the author date, not the committer date' "$OUT" ok docs/rebased.md "$DOC"
verdict 'B last-updated: dated before its commit' "$OUT" FAIL docs/early.md "$DOC"
finding "B last-updated: the finding names the commit's date" "$OUT" docs/early.md 2020-03-04
echo 'Edited.' >> docs/dated.md
echo 'Edited.' >> docs/rebased.md; git add docs/rebased.md
put docs/fresh.md 'Last updated 2020-03-04'
put docs/today.md "Last updated $TODAY"
changed "$u" main
finding 'B last-updated: an unstaged edit is compared with today' "$OUT" docs/dated.md "$TODAY"
finding 'B last-updated: a staged edit is compared with today' "$OUT" docs/rebased.md "$TODAY"
finding 'B last-updated: an untracked file is compared with today' "$OUT" docs/fresh.md "$TODAY"
verdict "B last-updated: an untracked file dated today" "$OUT" ok docs/today.md "$DOC"

# A linked worktree, run from it, with CLAUDE_PROJECT_DIR naming the main checkout.
w=$tmp/w; new_repo "$w"; skeleton; commit start
git worktree add -q "$w/.claude/worktrees/wt" -b topic || exit 1
put "$w/docs/inmain.md" 'The color.'
put "$w/.claude/worktrees/wt/docs/inwt.md" 'The color.'
git -C "$w/.claude/worktrees/wt" add -A && git -C "$w/.claude/worktrees/wt" commit -q -m work
(cd "$w/.claude/worktrees/wt" && CLAUDE_PROJECT_DIR=$w "$HOOK" --changed main </dev/null) \
  >"$OUT" 2>"$ERR"; got=$?
is "B worktree: exit 1 for its branch's finding" 1
verdict "B worktree: reads the worktree's branch" "$OUT" FAIL docs/inwt.md "$DOC"
lacks "B worktree: not the main checkout's files" "$OUT" inmain.md

# Cannot run: exit 2, a message on stderr and no report.
refused() { # label, text the message holds (uses got, OUT, ERR)
  if [ "$got" = 2 ] && grep -qF -- "$2" "$ERR" && [ ! -s "$OUT" ]; then pass "$1"
  else flunk "$1" "want exit 2 and '$2' on stderr only; got $got: $(head -n 2 "$ERR")"; fi
}
changed "$b"; refused 'B no base' 'needs a base'
changed "$b" no-such-ref; refused 'B a base that does not exist' 'no-such-ref is not a commit'
changed "$b" 'HEAD^{tree}'; refused 'B a base that is not a commit' '} is not a commit'
other=$(cd "$b" && git commit-tree -m other "$(git rev-parse 'HEAD^{tree}')") || exit 1
changed "$b" "$other"; refused 'B a base with no shared history' 'share no commit'
mkdir "$tmp/nogit"
changed "$tmp/nogit" main; refused 'B a folder outside any repository' 'not in a git repository'
# A PATH holding the usual tools, less jq (--changed does without it) and then less git.
tools() { # folder, extra tools to link
  t=$1; shift; mkdir "$t" || exit 1
  for c in bash sh env cat dirname basename sed awk grep sort uniq date cut paste head tail tr wc \
    mktemp rm mkdir cp mv ln comm xargs find readlink stat "$@"; do
    p=$(command -v "$c") || continue
    case "$p" in /*) ln -s "$p" "$t/$c" || exit 1 ;; esac
  done
}
tools "$tmp/nojq" git
tools "$tmp/nogitbin" jq
(cd "$b" && PATH=$tmp/nojq "$HOOK" --changed main </dev/null) >"$OUT" 2>"$ERR"; got=$?
is 'B no jq on PATH: findings still exit 1' 1
if [ -s "$R" ] && cmp -s "$R" "$OUT"; then pass 'B no jq on PATH: the same report'
else flunk 'B no jq on PATH: the same report' "the report differs: $(head -n 3 "$ERR")"; fi
(cd "$b" && PATH=$tmp/nogitbin "$HOOK" --changed main </dev/null) >"$OUT" 2>"$ERR"; got=$?
refused 'B no git on PATH' 'not in a git repository'

# ---------------------------------------------------------------------------------------------
# Part C: run by hand.
(cd "$a" && "$HOOK" </dev/null) >"$OUT" 2>"$ERR"; got=$?
is 'C no arguments and empty input: exit 1' 1
if grep -qi 'nothing.*checked' "$ERR"; then pass 'C no arguments: says nothing was checked'
else flunk 'C no arguments: says nothing was checked' 'no such message on stderr'; fi
(cd "$a" && "$HOOK" --no-such-option </dev/null) >"$OUT" 2>"$ERR"; got=$?
is 'C an unknown argument: exit 2' 2

exit "$fail"
