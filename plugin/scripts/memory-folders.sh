#!/bin/sh
# Read-only input for /minnel:vacuum: lists Claude Code's auto-memory folders across projects, so
# a note saved in the wrong project, or a folder a finished project left behind, can be found.
# /retro's config-audit.sh reads one project's folder; this reads every one.
#
# Claude Code keeps a project's auto memory in <projects>/<project>/memory/: a MEMORY.md index and
# one Markdown file a note. For each folder that holds an index or a note, this prints:
# - the folder's name;
# - the project's path and whether it still exists. Claude Code names a project's folder after
#   the path the session started in, with each character that isn't an ASCII letter or digit
#   turned into "-". The path is the "cwd" a session transcript (<project>/*.jsonl) records: the
#   five newest are read, a /.claude/worktrees/<name> tail is dropped, and the first path that
#   exists wins over one that is gone. A cwd holding a backslash (a JSON escape) is skipped, and
#   so is one whose letters and digits aren't the folder name's: a session can begin elsewhere
#   and move in. A name longer than 200 characters is the path's first 200 and a suffix, so
#   there the cwd need only start with them. Claude Code deletes old transcripts, so an idle
#   folder often has none. The script then walks the filesystem from ROOT for a folder whose
#   path spells the name, and says so when none does: the project is gone or moved, or its path
#   holds a character outside ASCII or runs past 200 characters. Two paths can spell one name
#   (a-b and a/b); the first found is printed. Claude Code documents none of this, so each line
#   says where its path came from;
# - the number of notes, the index's line count ("none" with no index), whether the memory
#   folder is a git repository, and whether a note or a transcript changed in the last 30 days.
#   A session started in a worktree or a subfolder under the project's folder keeps its
#   transcripts in a folder of its own, whose name starts with the project's, or with its
#   first 200 characters when the project's name is longer. Those transcripts count when the
#   newest began under the project's path and that folder has no memory of its own, which
#   would make it another project. A worktree kept outside the project's folder isn't found,
#   so its sessions don't count;
# - the index's lines as written, the first 200 of them (what loads at session start);
# - the notes the index doesn't name: a name counts as named when it follows a character
#   other than a letter, a digit, "_", "." or "-", so one.md isn't named by phone.md.
# A memory folder with neither an index nor a note is counted, not listed: Claude Code removes one
# once it has stayed empty for its transcript retention period. Notes in subfolders aren't
# counted. A folder moved with autoMemoryDirectory isn't under <projects>, so it isn't found.
#
# Run it by hand or from /minnel:vacuum. POSIX sh, writes nothing, and always exits 0: a missing
# folder or tool means less output.
# Usage: memory-folders.sh [PROJECTS-FOLDER [ROOT]]
# PROJECTS-FOLDER defaults to ~/.claude/projects. ROOT is the folder the names are resolved
# under, "/" by default: name another for a copy of a disk, as the tests do.

PROJECTS=${1:-}
[ -n "$PROJECTS" ] || PROJECTS="$HOME/.claude/projects"
case "$PROJECTS" in \~/*) PROJECTS="$HOME${PROJECTS#?}" ;; esac   # a quoted ~/ path
case "$PROJECTS" in /*) ;; *) PROJECTS=./$PROJECTS ;; esac   # a name starting "-" is no option
if [ ! -d "$PROJECTS" ]; then
  printf 'No projects folder, nothing to list: %s\n' "$PROJECTS"
  exit 0
fi
ROOT=${2:-}
ROOT=${ROOT%/}   # "/" and no argument are both the root

# cwd_of FILE: prints the first "cwd" value in a transcript, and stops reading there.
cwd_of() {
  awk 'match($0, /"cwd" *: *"[^"]*"/) {
         s = substr($0, RSTART, RLENGTH); sub(/^"cwd" *: *"/, "", s); sub(/"$/, "", s)
         print s; exit
       }' "$1"
}

# skel TEXT: prints its ASCII letters and digits, which a path and its folder name share.
skel() { printf '%s' "$1" | LC_ALL=C tr -cd 'A-Za-z0-9'; }

# cwds FOLDER SKEL LONG: prints "E path" (exists) or "G path" (gone) for each of the folder's
# five newest transcripts whose cwd spells SKEL, or with LONG set starts with it. A function
# of its own: bash 3.2 can't parse a case pattern inside $( ).
cwds() {
  ls -t "$1"/*.jsonl 2>/dev/null | head -5 | while IFS= read -r t; do
    c=$(cwd_of "$t")
    case "$c" in *\\*) continue ;; esac
    case "$c" in */.claude/worktrees/*) c=${c%%/.claude/worktrees/*} ;; esac
    k=$(skel "$c")
    if [ -n "$3" ]; then case "$k" in "$2"*) ;; *) continue ;; esac
    else [ "$k" = "$2" ] || continue; fi
    if [ -d "$c" ]; then printf 'E %s\n' "$c"; else printf 'G %s\n' "$c"; fi
  done
}

# resolve DIR REST: prints each folder under DIR whose path below it spells REST, once every
# character that isn't a letter or digit is turned into "-". Each awk line is what is left of
# REST, a slash, and the entry that spelt the part before it.
resolve() {
  ls -a "${1:-/}" 2>/dev/null | awk -v rest="$2" '
    $0 == "." || $0 == ".." { next }
    { s = $0; gsub(/[^A-Za-z0-9]/, "-", s) }
    s == rest { print "/" $0 }
    index(rest, s "-") == 1 && length(rest) > length(s) + 1 {
      print substr(rest, length(s) + 2) "/" $0
    }' |
    while IFS= read -r line; do
      [ -d "$1/${line#*/}" ] || continue
      if [ -z "${line%%/*}" ]; then printf '%s\n' "$1/${line#*/}"
      else resolve "$1/${line#*/}" "${line%%/*}"; fi
    done
}

# find_project FOLDER NAME: sets PHOW (exists, gone, name, nomatch or empty) and PPATH.
find_project() {
  PHOW='' PPATH=''
  long=''
  [ "${#2}" -gt 200 ] && long=${2%-*}   # without the suffix
  res=$(cwds "$1" "$(skel "${long:-$2}")" "$long" | awk '
    /^E / && e == "" { e = substr($0, 3) }
    /^G / && g == "" { g = substr($0, 3) }
    END { if (e != "") print "exists " e; else if (g != "") print "gone " g }')
  if [ -n "$res" ]; then
    PHOW=${res%% *} PPATH=${res#* }
    return
  fi
  case "$2" in -*) ;; *) return ;; esac   # not a name Claude Code made from a path
  # sed reads every path: head would stop at the first, and where SIGPIPE is ignored (a CI
  # runner) the next one printed would be an error on standard error.
  PPATH=$(resolve "$ROOT" "${2#-}" | sed -n 1p)
  if [ -n "$PPATH" ]; then PHOW=name; else PHOW=nomatch; fi
}

# named NOTE INDEX: true when INDEX names the file NOTE, at the start of a line or after a
# character other than a letter, a digit, "_", "." or "-".
named() {
  MF_NOTE=$1 awk 'BEGIN { b = ENVIRON["MF_NOTE"] }
    { l = " " $0
      while ((i = index(l, b)) > 0) {
        if (substr(l, i - 1, 1) !~ /[A-Za-z0-9_.-]/) { f = 1; exit }
        l = substr(l, i + length(b) - 1)
      }
    }
    END { exit !f }' "$2"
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
    if [ ! -f "$m/MEMORY.md" ] || ! named "$b" "$m/MEMORY.md"; then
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
    nomatch)     printf '   project: no folder matches the folder name\n' ;;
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
  set -- "$d"
  if [ -n "$PPATH" ]; then   # with the folders of sessions that began under the project's path
    stem=$d n=${d##*/}
    [ "${#n}" -gt 200 ] && stem=${d%-*}   # a long name shares only its first 200 characters
    for s in "$stem"-*/; do
      ls "$s"memory/*.md >/dev/null 2>&1 && continue   # a project of its own
      c=$(ls -t "$s"*.jsonl 2>/dev/null | head -1 | while IFS= read -r t; do cwd_of "$t"; done)
      case "$c" in "$PPATH"/*) set -- "$@" "$s" ;; esac
    done
  fi
  find "$@" -maxdepth 2 \( -name '*.md' -o -name '*.jsonl' \) -mtime -30 |
    sed -n 1p | grep -q . && recent=yes   # sed reads every line, as above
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
