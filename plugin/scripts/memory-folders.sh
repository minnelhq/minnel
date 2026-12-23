#!/bin/sh
# Read-only input for /minnel:vacuum: lists Claude Code's auto-memory folders across projects, so
# a note saved in the wrong project, or a folder a finished project left behind, can be found.
# /retro's config-audit.sh reads one project's folder; this reads every one.
#
# Claude Code keeps a project's auto memory in <projects>/<project>/memory/: a MEMORY.md index and
# one Markdown file a note. For each folder that holds an index or a note, this prints:
# - the folder's name;
# - the project's path and whether it still exists. The path is the "cwd" a session transcript
#   (<project>/*.jsonl) records: the five newest are read, a /.claude/worktrees/<name> tail is
#   dropped, and the first path that exists wins over one that is gone. A cwd holding a backslash
#   (a JSON escape) is skipped. With no transcript to go by, it is the folder's name with each
#   "-" turned into "/", when that names a folder that exists; a path part with a "-" or "." of
#   its own defeats that, and the path is then unknown. Claude Code documents neither form, so
#   each line says which one it came from;
# - the number of notes, the index's line count ("none" with no index), whether the memory
#   folder is a git repository, and whether a note or a transcript changed in the last 30 days;
# - the index's lines as written, the first 200 of them (what loads at session start);
# - the notes the index doesn't name.
# A memory folder with neither an index nor a note is counted, not listed: Claude Code removes one
# once it has stayed empty for its transcript retention period. Notes in subfolders aren't
# counted. A folder moved with autoMemoryDirectory isn't under <projects>, so it isn't found.
#
# Run it by hand or from /minnel:vacuum. POSIX sh, writes nothing, and always exits 0: a missing
# folder or tool means less output.
# Usage: memory-folders.sh [PROJECTS-FOLDER]   (default ~/.claude/projects)

PROJECTS=${1:-}
[ -n "$PROJECTS" ] || PROJECTS="$HOME/.claude/projects"
case "$PROJECTS" in \~/*) PROJECTS="$HOME/${PROJECTS#??}" ;; esac   # a quoted ~/ path
case "$PROJECTS" in /*) ;; *) PROJECTS=./$PROJECTS ;; esac   # a name starting "-" is no option
if [ ! -d "$PROJECTS" ]; then
  printf 'No projects folder, nothing to list: %s\n' "$PROJECTS"
  exit 0
fi

# cwd_of FILE: prints the first "cwd" value in a transcript, and stops reading there.
cwd_of() {
  awk 'match($0, /"cwd" *: *"[^"]*"/) {
         s = substr($0, RSTART, RLENGTH); sub(/^"cwd" *: *"/, "", s); sub(/"$/, "", s)
         print s; exit
       }' "$1"
}

# cwds FOLDER: prints "E path" (exists) or "G path" (gone) for each of its five newest transcripts.
# A function of its own: bash 3.2 can't parse a case pattern inside $( ).
cwds() {
  ls -t "$1"/*.jsonl 2>/dev/null | head -5 | while IFS= read -r t; do
    c=$(cwd_of "$t")
    case "$c" in *\\*) continue ;; esac
    case "$c" in */.claude/worktrees/*) c=${c%%/.claude/worktrees/*} ;; esac
    if [ -d "$c" ]; then printf 'E %s\n' "$c"; else printf 'G %s\n' "$c"; fi
  done
}

# find_project FOLDER NAME: sets PHOW (exists, gone, name or empty) and PPATH.
find_project() {
  PHOW='' PPATH=''
  res=$(cwds "$1" | awk '
    /^E / && e == "" { e = substr($0, 3) }
    /^G / && g == "" { g = substr($0, 3) }
    END { if (e != "") print "exists " e; else if (g != "") print "gone " g }')
  if [ -n "$res" ]; then
    PHOW=${res%% *} PPATH=${res#* }
    return
  fi
  cand=$(printf '%s' "$2" | tr - /)
  case "$cand" in /*) [ -d "$cand" ] && PHOW=name PPATH=$cand ;; esac
}

listed=0 empty=0
for d in "$PROJECTS"/*/; do
  d=${d%/}
  m=$d/memory
  [ -d "$m" ] || continue
  notes=0 unlisted=''
  for f in "$m"/*.md; do
    [ -f "$f" ] || continue
    b=${f##*/}
    [ "$b" = MEMORY.md ] && continue
    notes=$((notes + 1))
    if [ ! -f "$m/MEMORY.md" ] || ! grep -F -q -- "$b" "$m/MEMORY.md"; then
      unlisted="$unlisted${unlisted:+, }$b"
    fi
  done
  if [ "$notes" = 0 ] && [ ! -f "$m/MEMORY.md" ]; then
    empty=$((empty + 1))
    continue
  fi
  listed=$((listed + 1))

  printf '\n== %s\n' "${d##*/}"
  find_project "$d" "${d##*/}"
  case "$PHOW" in
    exists|gone) printf '   project: %s (%s; from a session transcript)\n' "$PPATH" "$PHOW" ;;
    name)        printf '   project: %s (exists; from the folder name)\n' "$PPATH" ;;
    *)           printf '   project: unknown\n' ;;
  esac
  if [ -f "$m/MEMORY.md" ]; then
    index=$(awk 'END { print NR }' "$m/MEMORY.md")
  else
    index=none
  fi
  git=no
  [ -e "$m/.git" ] && git=yes
  recent=no
  find "$d" -maxdepth 2 \( -name '*.md' -o -name '*.jsonl' \) -mtime -30 |
    grep -q . && recent=yes
  printf '   notes: %s, index lines: %s, git repository: %s, ' "$notes" "$index" "$git"
  printf 'changed in the last 30 days: %s\n' "$recent"
  if [ -f "$m/MEMORY.md" ]; then
    printf '   index:\n'
    awk -v max=200 '
      NR <= max { print "     " $0 }
      END { if (NR > max) print "     (" NR - max " more lines not shown)" }' "$m/MEMORY.md"
  fi
  [ -n "$unlisted" ] && printf '   not in the index: %s\n' "$unlisted"
done

printf '\nMemory folders with an index or a note: %s. Empty ones, not listed: %s.\n' \
  "$listed" "$empty"
exit 0
