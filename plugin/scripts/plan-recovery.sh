#!/bin/sh
# SessionStart and PreCompact hook for plan recovery: names the active plan and its current
# stage, so picking the work up after a compaction or a restart doesn't rest on the model choosing
# to re-read the plan.
#
# SessionStart: prints one line, which Claude Code adds to the session's context; with a stage, it
# asks for the accept skill (/accept, or /minnel:accept) before the stage is marked done.
# PreCompact: its output can only steer the compaction summary, so it asks the summary to keep the
# same facts.
# Prints nothing when no plan is active, apart from the paths line below.
#
# Paths: a project with its own layout names it in .claude/minnel.json (docs/plugin-guide.md), as
# definitionOfDone, backlog, plans, planPointer and changelog, each relative to the project. At
# SessionStart the hook prints one line naming those it finds, for the skills to use in place of
# their defaults. An absolute path, a .. component, a space at either end, a character outside
# letters, digits, ._/- and space, and a file that isn't one JSON object are ignored without a
# word: doctor.sh reports them, and takes the same rule from the same jq filter. An empty or .
# component is dropped, so work//plans/ is work/plans.
#
# The pointer is the first docs/plans/<name>.md (or plans/<name>.md, beside the pointer's file)
# path, other than a README, under a "## Now" or "## Active plan" heading: the backlog's Now
# section (Appendix F), else CLAUDE.md's Active plan section (Appendix D). Archived plans don't
# match. With "plans" set, the path is <plans>/<name>.md from the project root, or from the
# pointer's own folder when the plans folder is below it; a bare <name>.md is not a match.
# "backlog" moves the backlog, and "planPointer" names another file to read instead of either;
# without a heading in that one, the whole file is searched. The current stage is the "## Stage"
# heading marked [current], else the first one not marked [done] or [done YYYY-MM-DD].
#
# Settings: MINNEL_PLAN_RECOVERY=off turns the plan lines off, not the paths line, which the skills
# still need. MINNEL_PLAN_POINTER names the pointer's file as "planPointer" does, and wins over it.
#
# The root is the checkout of the hook input's cwd when it shares its repository with
# CLAUDE_PROJECT_DIR: in a worktree session, CLAUDE_PROJECT_DIR names the main checkout, whose
# plan may be behind. A cwd in another repository (cwd follows Claude's cd) doesn't count.
# A project may be a subfolder of its repository. CLAUDE_PROJECT_DIR is the folder the session
# started in, so the root is the nearest folder from there up, in that checkout, that holds
# .claude/minnel.json, .claude/rules/definition-of-done.md or docs/backlog.md; with none, it is the
# checkout. When cwd is another folder, the lines name the project's, since their paths start there.
# POSIX sh with jq and awk; text from the plan is printed with printf, never echo, whose
# backslash escapes differ between shells. Always exits 0.

INPUT=$(cat)
EVENT=$(printf '%s\n' "$INPUT" | jq -r '.hook_event_name // empty' 2>/dev/null)
CWD=$(printf '%s\n' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)
common() { git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null; }
top() { git -C "$1" rev-parse --show-toplevel 2>/dev/null; }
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
ROOT=${CLAUDE_PROJECT_DIR:-${CWD:-$(pwd)}}
PREFIX=$(git -C "$ROOT" rev-parse --show-prefix 2>/dev/null)
ROOT_COMMON=$(common "$ROOT")
CHECKOUT=$(top "$ROOT")
CWD_TOP=""
[ -n "$CWD" ] && CWD_TOP=$(top "$CWD")
# Use the cwd's checkout only when it is a worktree of the project's repository.
if [ -n "$CWD_TOP" ] && [ -n "$ROOT_COMMON" ] && [ "$(common "$CWD_TOP")" = "$ROOT_COMMON" ]; then
  CHECKOUT=$CWD_TOP
fi
IN=""
if [ -n "$CHECKOUT" ]; then
  find_sub "$CHECKOUT" "$PREFIX"
  ROOT=$CHECKOUT${SUB:+/$SUB}
  CWD_IN=$([ -n "$CWD_TOP" ] && git -C "$CWD" rev-parse --show-prefix 2>/dev/null)
  if [ -n "$SUB" ] && [ "$CWD_TOP/$CWD_IN" != "$ROOT/" ]; then IN=" in the repository's $SUB/ folder"; fi
fi

# setting FILTER: runs a jq filter over the usable paths in .claude/minnel.json, as an object.
PATHS="$ROOT/.claude/minnel.json"
setting() {
  [ -f "$PATHS" ] || return 0
  jq -rs 'def usable: strings | select(test("[^A-Za-z0-9._/ -]") | not)
      | select(startswith("/") | not) | split("/") | select(index("..") | not)
      | map(select(. != "" and . != ".")) | join("/")
      | select(test("^ | $") | not) | select(test("[^./ ]"));
    if length == 1 then .[0] else empty end | objects
    | with_entries(.value = ([.value | usable] | first) | select(.value != null)) | '"$1" \
    "$PATHS" 2>/dev/null
}

if [ "$EVENT" != PreCompact ]; then
  NAMED=$(setting '[(.definitionOfDone // empty | "the Definition of Done is \(.)"),
    (.backlog // empty | "the backlog is \(.)"), (.plans // empty | "plans are in \(.)/"),
    (.planPointer // empty | "the active-plan pointer is in \(.)"),
    (.changelog // empty | "the changelog is \(.)")] | join("; ")')
  [ -n "$NAMED" ] && printf '%s\n' "Minnel paths for this project$IN (.claude/minnel.json): $NAMED. Where a Minnel skill gives a default path for one of these, use this path instead."
fi
[ "${MINNEL_PLAN_RECOVERY:-on}" = off ] && exit 0
PLANS=$(setting '.plans // empty')

# pointer FILE WHOLE: prints the first plan path in the file's Now or Active plan section, or
# anywhere in the file when WHOLE is 1 and it has neither heading. Exits 1 when the file has
# neither heading (and WHOLE is 0), so the next default can be tried.
pointer() {
  # With "plans" set: that folder, and the same folder as seen from the pointer's file, if below it.
  beside=""
  from=$(dirname -- "${1#"$ROOT"/}")
  case "$PLANS" in "$from"/*) beside=${PLANS#"$from"/} ;; esac
  awk -v whole="$2" -v dir="$PLANS" -v beside="$beside" '
    # The name of a plan in folder d when s has a path to one at i, matched as text: a folder name
    # may hold characters a regex reads as its own. A longer path that ends the same is no match.
    function named(s, i, d,   before) {
      if (d == "" || substr(s, i, length(d) + 1) != d "/") return ""
      before = substr(s, 1, i - 1)
      if (before !~ /(^|[^A-Za-z0-9._\/-])(\.\.?\/)*$/) return ""
      if (d != dir && before ~ /\.\.\/$/) return ""
      s = substr(s, i + length(d) + 1)
      if (!match(s, /^[A-Za-z0-9._-]+\.md/) || substr(s, 1, RLENGTH) == "README.md") return ""
      return substr(s, 1, RLENGTH)
    }
    function plan(s,   i, p) {
      if (dir != "") {
        for (i = 1; i <= length(s); i++) {
          p = named(s, i, dir); if (p == "") p = named(s, i, beside)
          if (p != "") return dir "/" p
        }
        return ""
      }
      # The first plan path on the line, skipping a README: the pointer may live there.
      while (match(s, /(docs\/)?plans\/[A-Za-z0-9._-]+\.md/)) {
        p = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
        if (p !~ /\/README\.md$/) return p
      }
      return ""
    }
    /^## / { h = tolower($0); insec = (h ~ /^## +(now|active plan)/); if (insec) seen = 1; next }
    insec && found == ""   { found = plan($0) }
    anywhere == ""         { anywhere = plan($0) }
    END {
      if (seen) { if (found != "") print found; exit 0 }
      if (whole == 1) { if (anywhere != "") print anywhere; exit 0 }
      exit 1
    }' "$1" 2>/dev/null
}

POINTER=${MINNEL_PLAN_POINTER:-$(setting '.planPointer // empty')}
if [ -n "$POINTER" ]; then
  SOURCE="$ROOT/$POINTER"
  [ -f "$SOURCE" ] || exit 0
  PLAN=$(pointer "$SOURCE" 1)
else
  PLAN=""
  BACKLOG=$(setting '.backlog // empty')
  for SOURCE in "$ROOT/${BACKLOG:-docs/backlog.md}" "$ROOT/CLAUDE.md"; do
    [ -f "$SOURCE" ] || continue
    PLAN=$(pointer "$SOURCE" 0) && break
  done
fi
[ -n "$PLAN" ] || exit 0

# docs/plans/... is relative to the project, as is a path in the "plans" folder; plans/... to the
# pointer's own directory.
case "$PLANS:$PLAN" in
  ?*:*|:docs/*) PLAN_FILE="$ROOT/$PLAN" ;;
  *)            PLAN_FILE="$(dirname -- "$SOURCE")/$PLAN" ;;
esac
SHOWN=${PLAN_FILE#"$ROOT"/}

if [ ! -f "$PLAN_FILE" ]; then
  [ "$EVENT" = PreCompact ] && exit 0
  printf '%s\n' "The active-plan pointer$IN names $SHOWN, which doesn't exist. Ask which plan is active before continuing planned work."
  exit 0
fi

STAGE=$(awk '
  /^## Stage/ {
    s = substr($0, 4); gsub(/[ \t]+/, " ", s); sub(/ $/, "", s)
    if (s ~ /\[current\]/ && cur == "") cur = s
    if (s !~ /\[done( [0-9][0-9-]*)?\]/ && open == "") open = s
    any = 1
  }
  END { if (cur != "") print cur; else if (open != "") print open; else if (any) print "-" }
' "$PLAN_FILE" 2>/dev/null)

case "$STAGE" in
  "")  AT="" ;;
  -)   AT=", with every stage marked done" ;;
  *)   AT=", at $STAGE" ;;
esac

if [ "$EVENT" = PreCompact ]; then
  printf '%s\n' "Keep in the summary that the active plan$IN is $SHOWN$AT, and that its work continues from there."
elif [ -n "$STAGE" ] && [ "$STAGE" != - ]; then
  printf '%s\n' "Active plan$IN: $SHOWN$AT. Read that stage of the plan before continuing its work, and run the accept skill before marking the stage done."
else
  printf '%s\n' "Active plan$IN: $SHOWN$AT. Read it before continuing its work."
fi
exit 0
