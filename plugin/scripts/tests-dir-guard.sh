#!/bin/bash
# PreToolUse "Write|Edit" guard for the test-writer subagent (Appendix B).
# Plugin agents ignore frontmatter hooks, so this runs for every Write or Edit and acts
# only when the call comes from test-writer; agent_type is "<plugin>:test-writer" then.
INPUT=$(cat)
AGENT=$(printf '%s\n' "$INPUT" | jq -r '.agent_type // empty')
case "$AGENT" in
  *:test-writer|test-writer) ;;
  *) exit 0 ;;
esac

FILE=$(printf '%s\n' "$INPUT" | jq -r '.tool_input.file_path // empty')
[ -z "$FILE" ] && exit 0
PROJ=${CLAUDE_PROJECT_DIR:-$PWD}
REL=${FILE#"$PROJ"/}

# A path that climbs out of a directory with ".." never counts, whatever it resolves to: git
# below resolves it through symlinks, so check the path as given first.
case "/$FILE/" in
  */../*) REL="" ;;
  *)
    # In a worktree session (the desktop app's, or after EnterWorktree) Claude Code runs this
    # from the main checkout with CLAUDE_PROJECT_DIR set to it, so a file in a worktree
    # elsewhere would look outside the project. When the file's own checkout shares its
    # repository with CLAUDE_PROJECT_DIR, take the path relative to that checkout instead. Git
    # reports the nearest existing directory's place in its checkout, so a new test directory
    # works too.
    DIR=$(dirname -- "$FILE")
    while [ ! -d "$DIR" ] && [ "$DIR" != / ] && [ "$DIR" != . ]; do DIR=$(dirname -- "$DIR"); done
    FILE_COMMON=$(git -C "$DIR" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
    PROJ_COMMON=$(git -C "$PROJ" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
    if [ -n "$FILE_COMMON" ] && [ "$FILE_COMMON" = "$PROJ_COMMON" ] &&
       PREFIX=$(git -C "$DIR" rev-parse --show-prefix 2>/dev/null); then
      REST=${FILE#"$DIR"}
      REL=$PREFIX${REST#/}
    else
      # Otherwise the path counts only if its nearest existing directory resolves, through
      # any symlink, inside the project: a tests/ link to another repository or a folder
      # outside it is not a test directory of this one.
      PROJ_P=$(cd -P -- "$PROJ" 2>/dev/null && pwd -P)
      DIR_P=$(cd -P -- "$DIR" 2>/dev/null && pwd -P)
      if [ -n "$PROJ_P" ]; then
        case "$DIR_P/" in
          "$PROJ_P"/*) ;;
          *) REL="" ;;
        esac
      fi
    fi
    ;;
esac

# Outside the project: never a test file. (A ".." was rejected above.)
case "$REL" in
  /*) REL="" ;;
esac
# Allowed when any directory in the path is a test directory: one of these names, or a name ending
# in "Tests" (Swift's Tests/, Xcode's AppTests/, .NET's App.Tests/).
case "/$REL" in
  */test/*|*/tests/*|*/__tests__/*|*/spec/*|*/specs/*|*Tests/*) exit 0 ;;
esac
# Allowed when the file's own name is one a Go, Python, JavaScript or TypeScript test runner
# collects, for tests kept beside the source. Only the last part of the path is matched: "*" in a
# pattern crosses "/", so a folder named test_helpers/ would count otherwise. It comes from REL,
# which is empty for a path rejected above.
case "${REL##*/}" in
  *_test.go|test_*.py|*_test.py|conftest.py) exit 0 ;;
  *.test.[jt]s|*.test.[jt]sx|*.test.[cm][jt]s) exit 0 ;;
  *.spec.[jt]s|*.spec.[jt]sx|*.spec.[cm][jt]s) exit 0 ;;
esac
echo "Blocked: test-writer edits only test files: under a test directory (test/, tests/, __tests__/, spec/, specs/, or a name ending in Tests), or named as a test (*_test.go, test_*.py, *_test.py, conftest.py, *.test.<ext> or *.spec.<ext> with a JavaScript or TypeScript extension). Report the production change needed instead." >&2
exit 2
