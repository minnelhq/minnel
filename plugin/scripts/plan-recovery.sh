#!/bin/sh
# SessionStart and PreCompact hook for plan recovery (§3): names the active plan and its current
# stage, so picking the work up after a compaction or a restart doesn't rest on the model choosing
# to re-read the plan.
#
# SessionStart: prints one line, which Claude Code adds to the session's context; with a stage, it
# asks for the accept skill (/accept, or /minnel:accept) before the stage is marked done.
# PreCompact: its output can only steer the compaction summary, so it asks the summary to keep the
# same facts.
# Prints nothing when no plan is active.
#
# The pointer is the first docs/plans/<name>.md (or plans/<name>.md, beside the pointer's file)
# path, other than a README, under a "## Now" or "## Active plan" heading: the backlog's Now
# section (Appendix F), else CLAUDE.md's Active plan section (Appendix D). Archived plans don't
# match. The current stage is the "## Stage" heading marked [current], else the first one not
# marked [done] or [done YYYY-MM-DD].
#
# Settings: MINNEL_PLAN_RECOVERY=off turns the hook off. MINNEL_PLAN_POINTER names the pointer's
# file, relative to the project; without either heading, the whole file is searched.
#
# The root is the checkout of the hook input's cwd when it shares its repository with
# CLAUDE_PROJECT_DIR: in a worktree session, CLAUDE_PROJECT_DIR names the main checkout, whose
# plan may be behind. A cwd in another repository (cwd follows Claude's cd) doesn't count.
# POSIX sh with jq and awk; text from the plan is printed with printf, never echo, whose
# backslash escapes differ between shells. Always exits 0.

[ "${MINNEL_PLAN_RECOVERY:-on}" = off ] && exit 0

INPUT=$(cat)
EVENT=$(printf '%s\n' "$INPUT" | jq -r '.hook_event_name // empty' 2>/dev/null)
CWD=$(printf '%s\n' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)
common() { git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null; }
ROOT=${CLAUDE_PROJECT_DIR:-${CWD:-$(pwd)}}
TOP=""
[ -n "$CWD" ] && TOP=$(git -C "$CWD" rev-parse --show-toplevel 2>/dev/null)
if [ -n "$TOP" ] && [ "$TOP" != "$ROOT" ]; then
  ROOT_COMMON=$(common "$ROOT")
  # Use the cwd's checkout only when it is a worktree of the project's repository.
  if [ -n "$ROOT_COMMON" ] && [ "$(common "$TOP")" = "$ROOT_COMMON" ]; then ROOT=$TOP; fi
fi

# pointer FILE WHOLE: prints the first plan path in the file's Now or Active plan section, or
# anywhere in the file when WHOLE is 1 and it has neither heading. Exits 1 when the file has
# neither heading (and WHOLE is 0), so the next default can be tried.
pointer() {
  awk -v whole="$2" '
    function plan(s) {
      # The first plan path on the line, skipping a README: the pointer may live there (§3).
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

if [ -n "${MINNEL_PLAN_POINTER:-}" ]; then
  SOURCE="$ROOT/$MINNEL_PLAN_POINTER"
  [ -f "$SOURCE" ] || exit 0
  PLAN=$(pointer "$SOURCE" 1)
else
  PLAN=""
  for SOURCE in "$ROOT/docs/backlog.md" "$ROOT/CLAUDE.md"; do
    [ -f "$SOURCE" ] || continue
    PLAN=$(pointer "$SOURCE" 0) && break
  done
fi
[ -n "$PLAN" ] || exit 0

# docs/plans/... is relative to the project; plans/... to the pointer's own directory.
case "$PLAN" in
  docs/*) PLAN_FILE="$ROOT/$PLAN" ;;
  *)      PLAN_FILE="$(dirname -- "$SOURCE")/$PLAN" ;;
esac
SHOWN=${PLAN_FILE#"$ROOT"/}

if [ ! -f "$PLAN_FILE" ]; then
  [ "$EVENT" = PreCompact ] && exit 0
  printf '%s\n' "The active-plan pointer names $SHOWN, which doesn't exist. Ask which plan is active before continuing planned work."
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
  printf '%s\n' "Keep in the summary that the active plan is $SHOWN$AT, and that its work continues from there."
elif [ -n "$STAGE" ] && [ "$STAGE" != - ]; then
  printf '%s\n' "Active plan: $SHOWN$AT. Read that stage of the plan before continuing its work, and run the accept skill before marking the stage done."
else
  printf '%s\n' "Active plan: $SHOWN$AT. Read it before continuing its work."
fi
exit 0
