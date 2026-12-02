#!/bin/sh
# SessionStart hook (startup): tells the user when a newer release of this plugin is out.
#
# It compares the version in the loaded copy's own plugin.json with the latest v* tag of the
# repository that plugin.json names. In a worktree the CLI and the desktop app load different
# install entries, and the loaded copy's version is the one that matters in both.
#
# The latest tag comes from a cache in CLAUDE_PLUGIN_DATA. When the cache is missing or more than
# a day old, a background git ls-remote refreshes it for the next session, so session start never
# waits on the network. Offline, the last version found stands; without jq or a data folder,
# it says nothing.
#
# When a newer release is out it prints a systemMessage, which the CLI shows the user. The
# desktop app doesn't show one (seen on desktop app 7.37095.0, which runs Claude Code 2.1.331),
# so when CLAUDE_CODE_ENTRYPOINT is claude-desktop it also gives Claude additionalContext asking
# it to pass the notice on.
#
# Settings: MINNEL_UPDATE_CHECK=off turns it off. MINNEL_LATEST_VERSION names the latest release
# and skips the lookup, as in doctor.sh.
# POSIX sh with jq, awk and git. Always exits 0.

[ "${MINNEL_UPDATE_CHECK:-on}" = off ] && exit 0

HERE=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
PLUGIN_ROOT=${CLAUDE_PLUGIN_ROOT:-${HERE%/scripts}}
MANIFEST="$PLUGIN_ROOT/.claude-plugin/plugin.json"
NAME=$(jq -r '.displayName // .name // empty' "$MANIFEST" 2>/dev/null)
ID=$(jq -r '.name // empty' "$MANIFEST" 2>/dev/null)
VERSION=$(jq -r '.version // empty' "$MANIFEST" 2>/dev/null)
REPO=$(jq -r '.repository // empty' "$MANIFEST" 2>/dev/null)
[ -n "$VERSION" ] || exit 0

LATEST=${MINNEL_LATEST_VERSION:-}
if [ -z "$LATEST" ]; then
  DATA=${CLAUDE_PLUGIN_DATA:-}
  [ -n "$DATA" ] && [ -n "$REPO" ] || exit 0
  CACHE="$DATA/latest-release"
  [ -f "$CACHE" ] && LATEST=$(sed -n '1s/^\([0-9][0-9.]*\)$/\1/p' "$CACHE")
  if [ -z "$(find "$CACHE" -mtime -1 2>/dev/null)" ]; then
    # Refresh for the next session, detached so the hook doesn't wait for it. Touching the cache
    # first stops parallel sessions from each starting a lookup, and a failed lookup (offline)
    # from being retried before the next day; the cached version stays as it was.
    # Only the redirected subshell goes to the background: a backgrounded list would hold the
    # hook's stdout open, and Claude Code would wait for the lookup.
    if mkdir -p "$DATA" 2>/dev/null && touch "$CACHE" 2>/dev/null; then
      (
        tag=$(GIT_TERMINAL_PROMPT=0 git ls-remote --tags --refs "$REPO" 'v*' 2>/dev/null |
          sed -n 's|.*refs/tags/v\([0-9][0-9.]*\)$|\1|p' | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)
        if [ -n "$tag" ]; then printf '%s\n' "$tag" > "$CACHE.tmp" && mv "$CACHE.tmp" "$CACHE"; fi
      ) </dev/null >/dev/null 2>&1 &
    fi
  fi
fi
[ -n "$LATEST" ] || exit 0

newer() { # a b — true when dotted version a is newer than b
  awk -v a="$1" -v b="$2" 'BEGIN { n = split(a, x, "."); m = split(b, y, "."); k = n > m ? n : m
    for (i = 1; i <= k; i++) { if (x[i] + 0 > y[i] + 0) exit 0; if (x[i] + 0 < y[i] + 0) exit 1 }
    exit 1 }'
}
newer "$LATEST" "$VERSION" || exit 0

MSG="$NAME $LATEST is out; this session runs $VERSION. /$ID:doctor gives the update command for"
MSG="$MSG each install. MINNEL_UPDATE_CHECK=off turns this notice off."
if [ "${CLAUDE_CODE_ENTRYPOINT:-}" = claude-desktop ]; then
  jq -cn --arg m "$MSG" '{systemMessage: $m, hookSpecificOutput: {hookEventName: "SessionStart",
    additionalContext: ("Tell the user once, at the start of your first reply: " + $m)}}'
else
  jq -cn --arg m "$MSG" '{systemMessage: $m}'
fi
exit 0
