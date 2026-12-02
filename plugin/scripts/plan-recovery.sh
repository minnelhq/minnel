#!/bin/sh
# SessionStart and PreCompact hook for plan recovery (§3): names the active plan and its current
# stage, so picking the work up after a compaction or a restart doesn't rest on the model choosing
# to re-read the plan.
#
# SessionStart: prints one line, which Claude Code adds to the session's context. PreCompact: its
# output can only steer the compaction summary, so it asks the summary to keep the same facts.
# Prints nothing when no plan is active.
#
# The pointer is the first docs/plans/<name>.md (or plans/<name>.md, beside the pointer's file)
# path under a "## Now" or "## Active plan" heading: the backlog's Now section (Appendix F), else
# CLAUDE.md's Active plan section (Appendix D). Archived plans don't match. The current stage is
# the "## Stage" heading marked [current], else the first one not marked [done].
#
# Settings: MINNEL_PLAN_RECOVERY=off turns the hook off. MINNEL_PLAN_POINTER names the pointer's
# file, relative to the project; without either heading, the whole file is searched.
#
# The root is the checkout of the hook input's cwd: in a worktree session, CLAUDE_PROJECT_DIR
# names the main checkout, whose plan may be behind. POSIX sh with jq and awk; always exits 0.

[ "${MINNEL_PLAN_RECOVERY:-on}" = off ] && exit 0

INPUT=$(cat)
EVENT=$(printf '%s\n' "$INPUT" | jq -r '.hook_event_name // empty' 2>/dev/null)
CWD=$(printf '%s\n' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)
ROOT=""
[ -n "$CWD" ] && ROOT=$(git -C "$CWD" rev-parse --show-toplevel 2>/dev/null)
[ -n "$ROOT" ] || ROOT=${CLAUDE_PROJECT_DIR:-${CWD:-$(pwd)}}

# pointer FILE WHOLE: prints the first plan path in the file's Now or Active plan section, or
# anywhere in the file when WHOLE is 1 and it has neither heading. Exits 1 when the file has
# neither heading (and WHOLE is 0), so the next default can be tried.
pointer() {
  awk -v whole="$2" '
    function plan(s) {
      if (match(s, /(docs\/)?plans\/[A-Za-z0-9._-]+\.md/)) return substr(s, RSTART, RLENGTH)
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
  echo "The active-plan pointer names $SHOWN, which doesn't exist. Ask which plan is active before continuing planned work."
  exit 0
fi

STAGE=$(awk '
  /^## Stage/ {
    s = substr($0, 4); gsub(/[ \t]+/, " ", s); sub(/ $/, "", s)
    if (s ~ /\[current\]/ && cur == "") cur = s
    if (s !~ /\[done\]/ && open == "") open = s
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
  echo "Keep in the summary that the active plan is $SHOWN$AT, and that its work continues from there."
elif [ -n "$STAGE" ] && [ "$STAGE" != - ]; then
  echo "Active plan: $SHOWN$AT. Read that stage of the plan before continuing its work."
else
  echo "Active plan: $SHOWN$AT. Read it before continuing its work."
fi
exit 0
