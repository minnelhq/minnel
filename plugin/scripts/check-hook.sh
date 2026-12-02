#!/bin/sh
# PostToolUse hook (matcher Write|Edit|MultiEdit) for the check at the moment of the edit (§6):
# runs the command a project declares in MINNEL_CHECK_COMMAND, set under "env" in its
# .claude/settings.json, after each edit, so a failure reaches Claude beside the edit and a return
# to green prompts a commit (§7).
#
# Unset or empty, it does nothing. A command that exits non-zero: exit 2, with the command, its
# exit status and the last 30 lines of its output on stderr, which Claude sees beside the tool
# result. The first pass after a failure: exit 0 with additionalContext saying the check passes
# again, a green checkpoint to commit at. Every other pass prints nothing, so a passing edit
# costs no context.
#
# The command runs with sh -c in the edited file's checkout when that shares its repository with
# CLAUDE_PROJECT_DIR: in a worktree session CLAUDE_PROJECT_DIR names the main checkout, whose files
# aren't the ones edited. A project in a subfolder of its repository runs in that subfolder, and an
# edit outside it, or outside the project's repository, runs nothing. In a project that
# isn't a git repository, an edit under the project folder runs the command there.
# The failure mark is a file in the checkout's own git directory (git rev-parse --git-path), so each
# worktree keeps its own; outside git there is no mark, and every pass is silent.
#
# Runs synchronously, so keep the command quick: a targeted test or a type check, not the suite.
# POSIX sh with jq; the command's output is printed with printf, never echo.

CMD=${MINNEL_CHECK_COMMAND:-}
[ -n "$CMD" ] || exit 0
# Without jq it can't tell which file was edited, so it runs nothing rather than guess.
command -v jq >/dev/null 2>&1 || exit 0

INPUT=$(cat)
FILE=$(printf '%s\n' "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
CWD=$(printf '%s\n' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)
PROJECT=${CLAUDE_PROJECT_DIR:-${CWD:-$(pwd)}}
BASE=${CWD:-$PROJECT}
case "$FILE" in
  "") FILE="$BASE/." ;;
  /*) ;;
  *) FILE="$BASE/$FILE" ;;
esac
DIR=$(dirname -- "$FILE")

common() { git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null; }
PROJECT_COMMON=$(common "$PROJECT")
if [ -n "$PROJECT_COMMON" ]; then
  # Use the edited file's checkout only when it is a checkout of the project's repository.
  TOP=$(git -C "$DIR" rev-parse --show-toplevel 2>/dev/null)
  [ -n "$TOP" ] && [ "$(common "$TOP")" = "$PROJECT_COMMON" ] || exit 0
  # A project in a subfolder of its repository runs in that subfolder of the edited checkout,
  # and an edit outside the subfolder runs nothing.
  PREFIX=$(git -C "$PROJECT" rev-parse --show-prefix 2>/dev/null)
  ROOT=$TOP${PREFIX:+/${PREFIX%/}}
  if [ -n "$PREFIX" ]; then
    ROOT_P=$(cd -P -- "$ROOT" 2>/dev/null && pwd -P) || exit 0
    DIR_P=$(cd -P -- "$DIR" 2>/dev/null && pwd -P) || exit 0
    case "$DIR_P/" in "$ROOT_P"/*) ;; *) exit 0 ;; esac
  fi
else
  PROJECT_P=$(cd -P -- "$PROJECT" 2>/dev/null && pwd -P) || exit 0
  DIR_P=$(cd -P -- "$DIR" 2>/dev/null && pwd -P) || exit 0
  case "$DIR_P/" in "$PROJECT_P"/*) ;; *) exit 0 ;; esac
  ROOT=$PROJECT
fi

MARK=$(git -C "$ROOT" rev-parse --path-format=absolute --git-path minnel-check-failed 2>/dev/null)
OUT=$(cd -- "$ROOT" && sh -c "$CMD" 2>&1)
STATUS=$?

if [ "$STATUS" -ne 0 ]; then
  [ -n "$MARK" ] && : > "$MARK"
  {
    printf 'Check failed (exit %s): %s\n' "$STATUS" "$CMD"
    printf '%s\n' "$OUT" | tail -n 30
  } >&2
  exit 2
fi

if [ -n "$MARK" ] && [ -f "$MARK" ]; then
  rm -f -- "$MARK"
  MSG="The check passes again ($CMD): a green checkpoint."
  MSG="$MSG Commit the work if it is at a stopping point."
  jq -cn --arg m "$MSG" \
    '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
fi
exit 0
