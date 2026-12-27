#!/bin/sh
# Read-only input for /retro's pruning step (Appendix L): lists each configuration and memory
# file with its line count, every agent-memory note over 5 KB (an index, MEMORY.md, is not a
# note), then every file path those files name that no longer exists.
#
# Files read: the project's CLAUDE.md, .claude/CLAUDE.md, CLAUDE.local.md, .claude/rules/,
# .claude/agent-memory/ and .claude/agent-memory-local/, and the user's ~/.claude/CLAUDE.md,
# ~/.claude/rules/ and ~/.claude/agent-memory/. Symlinked rules and directories are followed.
# A path is a code span, a Markdown link target or an @import holding a "/" that starts with
# "/", "~/" or ".", ends with "/", or has a dot in its last part; one bare name (plans/) is not.
# Globs, placeholders (<name>), variables, URLs, git remotes (git@host:...), slash commands and
# anything with a space are skipped. A project file's relative path counts as present if it
# resolves against the project root, the top of its checkout or the file's own directory, or ends
# some file in the project (add-section/SKILL.md), or, for a directory ending in "/", appears in a
# project file's path. A user file applies to every project, so only its absolute and ~/ paths are
# checked.
# This is a heuristic: read each hit before acting on it, since a note may name an old path on
# purpose.
#
# An optional argument names Claude Code's auto-memory folder (~/.claude/projects/<project>/memory/
# or autoMemoryDirectory). How <project> is derived isn't documented and nothing exports the
# folder, so Claude passes the one its context names. A folder without a MEMORY.md is skipped
# with one line, so a wrong argument (/, ~/, the projects/ folder above it) isn't walked whole.
# Its Markdown files, none under a .git/ in it, join the line counts and the 5 KB check, and
# their paths are checked as a project file's.
# Its MEMORY.md is flagged when the part Claude Code measures passes what loads at session start:
# 200 lines or 25,000 characters. The docs say 25KB; Claude Code 2.1.354 warned past 25,000
# characters, not bytes, counting an emoji as two, and measured the file as the loads function
# below reads it.
#
# --start FOLDER, before that argument, gives the folder the session started in. The retro passes
# it, since Claude Code fills ${CLAUDE_PROJECT_DIR} into a skill's text but doesn't set it for a
# command Claude runs. Without a folder there, it is CLAUDE_PROJECT_DIR when set, else the current
# directory.
# Usage: config-audit.sh [--start FOLDER] [AUTO-MEMORY-FOLDER]
#
# Run it by hand or from /retro; it is not a hook, so it costs no context until asked for.
# POSIX sh, writes nothing, and always exits 0: a missing directory or tool means less output.

# The root is the current directory's checkout when it shares its repository with the start folder:
# in a worktree session Claude Code still names the main checkout, and the worktree's own files are
# the ones to audit. In that checkout it is the project's folder, which may be a subfolder: see
# find_sub.
# find_sub TOP PREFIX: sets SUB to the project's folder below TOP: the nearest, from TOP/PREFIX up,
# that holds one of these files. Empty when none does, so the project is TOP itself.
find_sub() {
  SUB=${2%/}
  while [ -n "$SUB" ]; do
    for f in .claude/minnel.json .claude/rules/definition-of-done.md docs/backlog.md; do
      [ -f "$1/$SUB/$f" ] && return
    done
    case "$SUB" in */*) SUB=${SUB%/*} ;; *) SUB="" ;; esac
  done
}
common() { git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null; }
ROOT=${CLAUDE_PROJECT_DIR:-$(pwd)}
if [ "${1:-}" = --start ]; then
  [ -d "${2:-}" ] && ROOT=$2
  shift; [ $# -gt 0 ] && shift
fi
PREFIX=$(git -C "$ROOT" rev-parse --show-prefix 2>/dev/null)
root_common=$(common "$ROOT")
CHECKOUT=$(git -C "$ROOT" rev-parse --show-toplevel 2>/dev/null)
TOP=$(git rev-parse --show-toplevel 2>/dev/null)
[ -n "$TOP" ] && [ -n "$root_common" ] && [ "$(common "$TOP")" = "$root_common" ] && CHECKOUT=$TOP
if [ -n "$CHECKOUT" ]; then find_sub "$CHECKOUT" "$PREFIX"; ROOT=$CHECKOUT${SUB:+/$SUB}; fi
USER_DIR="${HOME:-}/.claude"

MEM_ARG=${1:-}
case "$MEM_ARG" in \~/*) MEM_ARG="${HOME:-}/${MEM_ARG#??}" ;; esac   # a quoted ~/ path
while [ "${MEM_ARG%/}" != "$MEM_ARG" ] && [ "$MEM_ARG" != / ]; do MEM_ARG=${MEM_ARG%/}; done
MEM_DIR=
[ -n "$MEM_ARG" ] && [ -d "$MEM_ARG" ] && [ -f "$MEM_ARG/MEMORY.md" ] && MEM_DIR=$MEM_ARG

list_files() { # scope dir-or-file ... — prints "scope<TAB>path" for each Markdown file
  scope=$1; shift
  for p in "$@"; do
    if [ -f "$p" ]; then printf '%s\t%s\n' "$scope" "$p"
    elif [ -d "$p" ]; then
      find -L "$p" -type f -name '*.md' 2>/dev/null | sort | sed "s|^|$scope	|"
    fi
  done
}

files=$( {
  list_files project "$ROOT/CLAUDE.md" "$ROOT/.claude/CLAUDE.md" "$ROOT/CLAUDE.local.md" \
    "$ROOT/.claude/rules" "$ROOT/.claude/agent-memory" "$ROOT/.claude/agent-memory-local"
  [ -n "${HOME:-}" ] && list_files user "$USER_DIR/CLAUDE.md" "$USER_DIR/rules" "$USER_DIR/agent-memory"
  [ -n "$MEM_DIR" ] && find -L "$MEM_DIR" -name .git -prune -o -type f -name '*.md' -print 2>/dev/null |
    sort | sed 's|^|memory	|'
} )

show() { # absolute path -> path as printed: relative to the project, or ~/ for the user's
  case "$1" in
    "$ROOT"/*)   printf '%s' "${1#"$ROOT"/}" ;;
    "${HOME:-/nonexistent}"/*) printf '~/%s' "${1#"$HOME"/}" ;;
    *)           printf '%s' "$1" ;;
  esac
}

# Candidate paths in one file, as "line<TAB>path".
candidates() {
  awk -v q="'" '
    function keep(t, line) {
      sub(/#.*/, "", t)                       # drop a #fragment
      sub(/::.*/, "", t)                      # drop a test node id (tests/x.py::test_y)
      sub(/:[0-9]+(-[0-9]+)?$/, "", t)        # drop a :line or :line-line suffix
      sub(/[.,;:)]+$/, "", t)                 # drop trailing punctuation
      if (t == "" || t !~ /\//) return
      if (t ~ /[ *?<>{}$|=]/ || index(t, "[") || index(t, "]") || index(t, q) || index(t, "\"")) return
      if (t ~ /^[^\/@]+@[^\/:]+:/) return       # a git remote (git@host:o/r.git)
      if (t ~ /\.\.\./ || t ~ /^[A-Za-z][A-Za-z0-9+.-]*:/) return
      if (t ~ /^\.git\// || t ~ /^[A-Za-z0-9-]+\.[A-Za-z.]+\//) return  # git internals, a bare domain
      u = t; sub(/\/$/, "", u)
      if (u !~ /^[.~]/ && u !~ /.\//) return     # one bare name (/release, plans/) is not a path
      n = split(u, part, "/")
      if (t ~ /^(\/|~\/|\.)/ || t ~ /\/$/ || part[n] ~ /\./) print line "\t" t
    }
    {
      s = $0
      while (match(s, /`[^`]+`/)) { keep(substr(s, RSTART + 1, RLENGTH - 2), FNR); s = substr(s, RSTART + RLENGTH) }
      s = $0
      while (match(s, /\]\([^) ]+[) ]/)) { keep(substr(s, RSTART + 2, RLENGTH - 3), FNR); s = substr(s, RSTART + RLENGTH) }
      s = $0
      while (match(s, /(^|[ \t])@[^ \t]+/)) {
        t = substr(s, RSTART, RLENGTH); sub(/^[ \t]*@/, "", t); keep(t, FNR); s = substr(s, RSTART + RLENGTH)
      }
    }' "$1" 2>/dev/null
}

# Lines are counted with awk's NR, as an editor counts them: wc -l misses a last line with no
# newline, which files Claude writes often have.
echo "Line counts:"
printf '%s\n' "$files" | while IFS='	' read -r scope f; do
  [ -n "$f" ] || continue
  printf '%6s  %s\n' "$(awk 'END { print NR }' "$f")" "$(show "$f")"
done

# A memory note past 5 KB (about 60 lines at 80 columns) is due a split or a trim (Appendix A).
big_notes() {
  printf '%s\n' "$files" | while IFS='	' read -r scope f; do
    case "$f" in */MEMORY.md) continue ;; esac
    if [ "$scope" != memory ]; then
      case "$f" in
        "$ROOT"/.claude/agent-memory/*|"$ROOT"/.claude/agent-memory-local/*|"$USER_DIR"/agent-memory/*) ;;
        *) continue ;;
      esac
    fi
    b=$(wc -c < "$f" | tr -d ' ')
    [ "$b" -gt 5120 ] && printf '%6s KB  %s\n' "$(( (b + 1023) / 1024 ))" "$(show "$f")"
  done
}
echo "Memory notes over 5 KB:"
big=$(big_notes)
if [ -n "$big" ]; then printf '%s\n' "$big"; else echo "  none"; fi

# loads FILE: prints an auto-memory index as Claude Code counts it against its limits, as 2.1.354
# did in trials, with no newline after the last line.
# - Frontmatter goes: a "---" first line, up to the first "---" after it, wherever on a line that
#   is. Text after that "---" stays; frontmatter that is never closed stays whole.
# - Each HTML comment that starts a line goes, with the empty lines after it, when it is closed
#   and outside a code fence. Text after its "-->" stays as a line, less any further comments in
#   it. A comment inside a line stays.
# - A comment indented one to three spaces goes too, unless it continues a paragraph (the line
#   before it is text outside a list) or sits as far in as the text of the list item above it.
# - Blank lines at either end go, with the spaces before the first line and after the last.
# A fence is a line that starts with ``` or ~~~, up to the next line that starts the same way.
# It tracks only fences, list items and paragraphs that start at the margin, so other Markdown can
# shift the count by a comment's lines. Claude Code differed on an HTML block, a rule, a fence of
# four backticks or with text after an inner marker, a line that opens with a ``` code span, a
# "#tag" line, and a line of text straight after a list item. Not handled either: an indented
# fence or list, a list item whose text starts more than one space after its marker, and CRLF
# line endings, where frontmatter is counted too.
loads() {
  awk '
    { line[NR] = $0 }
    END {
      i = 1
      if (line[1] ~ /^---[ \t]*$/)
        for (j = 2; j <= NR; j++) {
          k = index(line[j], "---")
          if (k) { line[j] = substr(line[j], k + 3); i = j; break }
        }
      # item: how far in the text of the list item above starts, 0 outside a list.
      # text: outside a list, whether the line before is paragraph text.
      for (; i <= NR; i++) {
        s = line[i]
        if (fence != "") {
          if (substr(s, 1, 3) == fence) fence = ""
          out[++n] = s; continue
        }
        if (s ~ /^```/ || s ~ /^~~~/) {
          fence = substr(s, 1, 3); item = 0; text = 0
          out[++n] = s; continue
        }
        # ind: up to three leading spaces, counted one at a time. The awk of Ubuntu 24.04, mawk
        # 1.3.4 20240123, strips only one with sub(/^ ? ? ?/, ...) where there are two or three.
        ind = 0; while (ind < 3 && substr(s, ind + 1, 1) == " ") ind++
        c = substr(s, ind + 1)
        if (substr(c, 1, 4) == "<!--" && (!ind || (item ? ind < item : !text))) {
          t = substr(c, 5)
          last = (c ~ /^<!---?>/) ? i : NR  # "<!-->" and "<!--->" close on their own line or never
          for (j = i; j <= last; j++) {
            if (j > i) t = line[j]
            k = index(t, "-->")
            if (k) break
          }
          if (k) {                      # closed on line j: skip to it, keeping what follows "-->"
            i = j; item = 0; text = 0; tail = substr(t, k + 3)
            while ((a = index(tail, "<!--")) && (b = index(substr(tail, a + 4), "-->")))
              tail = substr(tail, 1, a - 1) substr(tail, a + b + 6)
            if (tail ~ /[^ \t]/) out[++n] = tail
            else while (i < NR && line[i + 1] == "") i++
            continue
          }
        }
        if (s ~ /^[-*+] /) item = 2
        else if (s ~ /^[0-9]+[.)] /) item = index(s, " ")
        else if (s ~ /^[^ \t]/) { item = 0; text = (s !~ /^#/) }
        else text = (s ~ /[^ \t]/)
        out[++n] = s
      }
      a = 1
      while (a <= n && out[a] !~ /[^ \t]/) a++
      while (n >= a && out[n] !~ /[^ \t]/) n--
      sub(/^[ \t]+/, "", out[a]); sub(/[ \t]+$/, "", out[n])
      for (i = a; i <= n; i++) printf "%s%s", out[i], (i < n ? "\n" : "")
    }' "$1"
}

# Auto memory loads only the first 200 lines or 25,000 characters of its MEMORY.md at session
# start. Claude Code counts a character as JavaScript does: one for each byte that does not
# continue a UTF-8 character, and one more for each character of four bytes (an emoji).
if [ -n "$MEM_DIR" ]; then
  echo "Auto-memory index past what loads (200 lines or 25,000 characters):"
  idx="$MEM_DIR/MEMORY.md"
  lines=$(loads "$idx" | awk 'END { print NR }')
  chars=$(loads "$idx" | LC_ALL=C tr -d '\200-\277' | wc -c | tr -d ' ')
  wide=$(loads "$idx" | LC_ALL=C tr -cd '\360-\367' | wc -c | tr -d ' ')
  chars=$((chars + wide))
  if [ "$lines" -gt 200 ] || [ "$chars" -gt 25000 ]; then
    printf '  %s  (%s lines, %s characters)\n' "$(show "$idx")" "$lines" "$chars"
  else echo "  none"; fi
elif [ -n "$MEM_ARG" ]; then
  printf 'No auto-memory folder with a MEMORY.md, skipped: %s\n' "$(show "$MEM_ARG")"
fi

exists() { # scope file path — true when the path resolves
  case "$3" in
    \~/*) [ -n "${HOME:-}" ] && [ -e "$HOME/${3#??}" ] ;;
    /*)    [ -e "$3" ] ;;
    *)     [ "$1" = user ] || [ -e "$ROOT/$3" ] || [ -e "${CHECKOUT:-$ROOT}/$3" ] ||
             [ -e "$(dirname "$2")/$3" ] || in_repo "$3" ;;
  esac
}
# The awk has no exit, so it reads the whole list: a reader that stopped at the first match
# would leave printf writing to a closed pipe, an error on standard error where SIGPIPE is
# ignored (a CI runner).
in_repo() { # path — a directory appears in a project file's path; a file ends one
  while [ "${1#./}" != "$1" ]; do set -- "${1#./}"; done   # ./x is written relative to somewhere
  [ -n "$1" ] || return 1
  printf '%s\n' "$repo_files" | t="/$1" awk 'BEGIN { t = ENVIRON["t"]; dir = (t ~ /\/$/) }
    dir ? index($0, t) : length($0) >= length(t) && substr($0, length($0) - length(t) + 1) == t {
      f = 1
    }
    END { exit !f }'
}
find_missing() {
  printf '%s\n' "$files" | while IFS='	' read -r scope f; do
    [ -n "$f" ] || continue
    candidates "$f" | while IFS='	' read -r ln p; do
      exists "$scope" "$f" "$p" || printf '  %s:%s: %s\n' "$(show "$f")" "$ln" "$p"
    done
  done
}

# The project's files, for the tail match; empty outside git, which skips that check.
repo_files=$(git -C "$ROOT" ls-files --cached --others --exclude-standard 2>/dev/null | sed 's|^|/|')

echo "Paths that no longer exist:"
missing=$(find_missing | awk '!seen[$0]++')
if [ -n "$missing" ]; then printf '%s\n' "$missing"; else echo "  none"; fi
exit 0
