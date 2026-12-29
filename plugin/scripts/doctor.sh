#!/bin/sh
# /minnel:doctor's checks (docs/plugin.md): reports how the plugin is installed and wired for the
# current project, one line per check, as OK, WARN or SKIP, with the fix for each WARN.
#
# Checks: the plugin's version at user scope, at the main checkout's project scope and at local
# scope, in the one entry that sets the repository's version, against the latest release tag on the
# marketplace's GitHub repository; entries that decide nothing: a worktree's own project-scope one,
# this folder's local-scope one when another is listed first, and those whose folder no longer
# exists; a code-reviewer agent in .claude/agents/ or
# ~/.claude/agents/ beside the plugin's; whether the Definition of Done and the working agreement
# are found, and the agreement's rules file has no paths: line; whether .claude/minnel.json, the
# paths file, is one JSON object of known keys and usable paths that exist; whether git ignores
# .claude/agent-memory/; whether jq is on PATH; the running copy's version against those installs,
# since a copy synced from the claude.ai account (desktop app) or --plugin-dir (CLI) can run in
# their place.
#
# The install checks read `claude plugin list --json` and `claude plugin marketplace list --json`
# with jq, and the latest tag with `git ls-remote`. MINNEL_LATEST_VERSION skips that network
# lookup.
#
# The argument is the folder the session started in. The skill passes it, since Claude Code fills
# ${CLAUDE_PROJECT_DIR} into a skill's text but doesn't set it for a command Claude runs. Without a
# folder there, it is CLAUDE_PROJECT_DIR when set, else the current directory. The checkout is the
# current directory's when it shares its repository with that folder, as in config-audit.sh: in a
# worktree session Claude Code still names the main checkout. The project may be a subfolder of it,
# found with find_sub. START is the start folder in that checkout: installs belong to it, and
# CLAUDE.md files, rules and agents load from it and every folder above it in the checkout.
# Usage: doctor.sh [START-FOLDER]
# POSIX sh; writes nothing, and always exits 0.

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
[ -d "${1:-}" ] && ROOT=$1
PREFIX=$(git -C "$ROOT" rev-parse --show-prefix 2>/dev/null)
root_common=$(common "$ROOT")
CHECKOUT=$(git -C "$ROOT" rev-parse --show-toplevel 2>/dev/null)
TOP=$(git rev-parse --show-toplevel 2>/dev/null)
[ -n "$TOP" ] && [ -n "$root_common" ] && [ "$(common "$TOP")" = "$root_common" ] && CHECKOUT=$TOP
START=$ROOT
SUB=""
if [ -n "$CHECKOUT" ]; then
  START=$CHECKOUT${PREFIX:+/${PREFIX%/}}
  find_sub "$CHECKOUT" "$PREFIX"
  ROOT=$CHECKOUT${SUB:+/$SUB}
fi
# The folders Claude Code loads from: START, then each one above it up to the checkout, one a line.
FOLDERS=$(d=$START; printf '%s\n' "$d"
  while [ -n "$CHECKOUT" ] && [ "$d" != "$CHECKOUT" ]; do d=${d%/*}; printf '%s\n' "$d"; done)
HERE=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
PLUGIN_ROOT=${CLAUDE_PLUGIN_ROOT:-${HERE%/scripts}}
NAME=$(sed -n 's/^[[:space:]]*"name":[[:space:]]*"\([^"]*\)".*/\1/p' \
  "$PLUGIN_ROOT/.claude-plugin/plugin.json" 2>/dev/null | head -n 1)
NAME=${NAME:-minnel}
# The running copy is the one this script belongs to, whichever install or synced copy that is.
RUNNING=$(sed -n 's/^[[:space:]]*"version":[[:space:]]*"\([^"]*\)".*/\1/p' \
  "$PLUGIN_ROOT/.claude-plugin/plugin.json" 2>/dev/null | head -n 1)

ok()   { printf 'OK    %s\n' "$*"; }
warn() { printf 'WARN  %s\n' "$*"; }
skip() { printf 'SKIP  %s\n' "$*"; }
newer() { # a b — true when dotted version a is newer than b
  awk -v a="$1" -v b="$2" 'BEGIN { n = split(a, x, "."); m = split(b, y, "."); k = n > m ? n : m
    for (i = 1; i <= k; i++) { if (x[i] + 0 > y[i] + 0) exit 0; if (x[i] + 0 < y[i] + 0) exit 1 }
    exit 1 }'
}
frontmatter_has() { # file pattern — true when the file's YAML frontmatter has a matching line
  awk -v p="$2" 'NR == 1 && /^---$/ { fm = 1; next } fm && /^---$/ { exit } fm && $0 ~ p { f = 1 }
    END { exit !f }' "$1" 2>/dev/null
}
show() { # absolute path -> as printed: relative to the project, or ~/ for the user's
  case "$1" in
    "$ROOT"/*) printf '%s' "${1#"$ROOT"/}" ;;
    "${HOME:-/nonexistent}"/*) printf '~/%s' "${1#"$HOME"/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

HAVE_JQ=
installed=   # the versions of the installs that decide what loads, space-separated
command -v jq >/dev/null 2>&1 && HAVE_JQ=1

[ -n "$SUB" ] && ok "project folder: $SUB/, in the repository at $CHECKOUT"

# --- Installs: version at each scope, and entries whose folder is gone ---
if [ -z "$HAVE_JQ" ]; then
  skip "install checks: they read the CLI's JSON with jq, which is not on PATH"
elif ! command -v claude >/dev/null 2>&1; then
  skip "install checks: the claude command is not on PATH"
else
  TAB=$(printf '\t')
  ENTRIES=$(claude plugin list --json 2>/dev/null | jq -r --arg n "$NAME" '
    .[]? | select((.id // "") | startswith($n + "@"))
    | select(.scope == "user" or .scope == "project" or .scope == "local")
    | [.id, .scope, (.version // "?"), (.projectPath // "")] | @tsv' 2>/dev/null)
  LATEST=${MINNEL_LATEST_VERSION:-}
  MKT=$(printf '%s\n' "$ENTRIES" | head -n 1 | cut -f 1 | sed -n 's/^[^@]*@//p')
  if [ -z "$LATEST" ] && [ -n "$MKT" ]; then
    REPO=$(claude plugin marketplace list --json 2>/dev/null | jq -r --arg m "$MKT" '
      .[]? | select(.name == $m and .source == "github") | .repo' 2>/dev/null | head -n 1)
    [ -n "$REPO" ] && LATEST=$(GIT_TERMINAL_PROMPT=0 git ls-remote --tags --refs \
      "https://github.com/$REPO.git" 'v*' 2>/dev/null |
      sed -n 's|.*refs/tags/v\([0-9][0-9.]*\)$|\1|p' | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)
  fi
  START_P=$(cd -P -- "$START" 2>/dev/null && pwd -P)   # an entry may name it through a symlink
  # Project scope belongs to the main checkout: worktree sessions load its version (the desktop
  # app's load the user-scope version when there is one). A worktree's own entry decides nothing,
  # though it can stop an update reaching the main checkout's (see in_front). In the desktop app
  # a copy synced from the claude.ai account loads in place of all of these; the running-copy
  # check below catches that. An install made in a subfolder records that folder. A project-scope
  # one loads only in sessions started there, since .claude/settings.json isn't inherited from a
  # parent; local scope is the whole repository's (see local_first).
  MAIN=$(git -C "$ROOT" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')
  MAIN_P=$([ -n "$MAIN" ] && cd -P -- "$MAIN/$PREFIX" 2>/dev/null && pwd -P)
  MAIN_P=${MAIN_P:-$START_P}
  # in_front ID: prints the folder of the project-scope entry an update moves instead of the main
  # checkout's, if there is one. An update moves the repository's first listed entry whose folder
  # exists, wherever it runs, while uninstall and install act on the folder they run in (Claude
  # Code 2.1.358). That entry may be another project's in the repository, so it is left alone. A
  # folder that is gone has no repository, so its entry never matches.
  in_front() {
    [ -n "$root_common" ] || return
    while IFS=$TAB read -r e_id e_scope _ e_path; do
      [ "$e_id" = "$1" ] && [ "$e_scope" = project ] || continue
      [ "$(common "$e_path")" = "$root_common" ] || continue
      [ "$(cd -P -- "$e_path" 2>/dev/null && pwd -P)" = "$MAIN_P" ] || printf '%s' "$e_path"
      return
    done <<EOF
$ENTRIES
EOF
  }
  # local_first ID: prints the folder of the local-scope entry that sets the version, if there is
  # one. Every folder a session starts in gets an entry, but the repository's first listed sets the
  # version in all its checkouts and subfolders, and it is the one an update moves from any of them
  # (Claude Code 2.1.358). A folder that is gone counts by its nearest parent that exists, so a
  # deleted worktree's entry inside the repository still decides. Outside git, only START's counts.
  local_first() {
    while IFS=$TAB read -r e_id e_scope _ e_path; do
      [ "$e_id" = "$1" ] && [ "$e_scope" = local ] || continue
      if [ -n "$root_common" ]; then
        near=$e_path
        while [ -n "$near" ] && [ ! -d "$near" ]; do
          case "$near" in */*) near=${near%/*} ;; *) near="" ;; esac
        done
        [ -n "$near" ] && [ "$(common "$near")" = "$root_common" ] || continue
      else
        [ "$(cd -P -- "$e_path" 2>/dev/null && pwd -P)" = "$START_P" ] || continue
      fi
      printf '%s' "$e_path"
      return
    done <<EOF
$ENTRIES
EOF
  }
  here=0
  while IFS=$TAB read -r id scope version path; do
    [ -n "$id" ] || continue
    first=; [ "$scope" = local ] && first=$(local_first "$id")
    if [ "$scope" != user ] && { [ -z "$first" ] || [ "$path" != "$first" ]; }; then
      if [ ! -d "$path" ]; then
        ok "a $scope-scope entry for $id names $path, which no longer exists. It decides nothing;" \
          "to tidy it away, back up ~/.claude/plugins/installed_plugins.json and delete the entry by" \
          "hand, since the CLI can't."
        continue
      fi
      path_p=$(cd -P -- "$path" 2>/dev/null && pwd -P)
      if [ "$scope" = project ] && [ "$path_p" = "$START_P" ] && [ "$START_P" != "$MAIN_P" ]; then
        ok "$id at project scope for this worktree: $version. This entry decides nothing:" \
          "sessions here load the main checkout's version, or the user-scope one in a desktop-app" \
          "worktree session when there is one, unless a copy synced from your claude.ai account" \
          "loads instead (see the running copy below)."
        continue
      fi
      if [ "$scope" = local ]; then
        [ "$path_p" = "$START_P" ] &&
          ok "$id at local scope for this folder: $version. This entry decides nothing: the one for" \
            "$first is listed first."
        continue
      fi
      [ "$path_p" = "$MAIN_P" ] || continue
    fi
    here=1
    case " $installed " in *" $version "*) ;; *) installed="$installed $version" ;; esac
    at="$id at $scope scope"
    if [ -z "$LATEST" ]; then
      ok "$at: $version (latest release not checked: offline, or not a GitHub marketplace)"
    elif newer "$LATEST" "$version"; then
      front=; [ "$scope" = project ] && front=$(in_front "$id")
      if [ -n "$front" ]; then
        warn "$at: $version, but the latest release is $LATEST. A project-scope update moves the" \
          "entry for $front instead, which is listed first. Reinstalling moves this one; it may" \
          "reorder the keys in .claude/settings.json, with the same content. In $path, run:" \
          "claude plugin marketplace update ${id#*@} &&" \
          "claude plugin uninstall $id --scope project --keep-data &&" \
          "claude plugin install $id --scope project"
        continue
      fi
      whose=; where=$path   # a local entry of another folder, or of one that is gone
      if [ "$scope" = local ]; then
        [ "$(cd -P -- "$path" 2>/dev/null && pwd -P)" = "$START_P" ] ||
          whose=" The entry for $path is listed first, so it sets the version for the whole repository."
        [ -d "$path" ] || where=$START
      fi
      warn "$at: $version, but the latest release is $LATEST.$whose Run: claude plugin update $id --scope $scope" \
        "$([ "$scope" = user ] || printf 'in %s' "$where")"
    else
      ok "$at: $version, the latest release"
    fi
  done <<EOF
$ENTRIES
EOF
  [ "$here" = 1 ] ||
    skip "install checks: no user-scope entry and none for this project; the plugin may be loaded another way, such as --plugin-dir"
fi

# --- The running copy: its version against the installs that should load ---
# In the desktop app a copy synced from the claude.ai account runs in place of every local
# install of the same name, and a --plugin-dir copy does in the CLI, so an update can leave the
# running copy behind.
if [ -z "$RUNNING" ]; then
  skip "running copy: no version in $(show "$PLUGIN_ROOT")/.claude-plugin/plugin.json"
elif [ -z "$installed" ]; then
  ok "running copy: $NAME $RUNNING, from $(show "$PLUGIN_ROOT")"
else
  case " $installed " in
    *" $RUNNING "*) ok "running copy: $NAME $RUNNING, an installed version" ;;
    *) warn "running copy: $NAME $RUNNING, from $(show "$PLUGIN_ROOT"), but the installs above" \
         "are at$(printf '%s' "$installed" | sed 's/ /, /g; s/^,//'). In the desktop app a copy" \
         "synced from your claude.ai account runs in place of local installs: refresh it in" \
         "claude.ai's plugin settings, then start a new session. In the CLI a --plugin-dir copy" \
         "runs in their place." ;;
  esac
fi

# --- Agents beside the plugin's reviewer ---
found=0
while IFS= read -r d; do
  for f in "$d"/.claude/agents/*.md; do
    [ -f "$f" ] || continue
    if frontmatter_has "$f" '^name:[[:space:]]*code-reviewer[[:space:]]*$'; then
      found=1
      warn "agent: $(show "$f") is a code-reviewer beside $NAME:code-reviewer, and a request for \"the" \
        "code reviewer\" can run it instead. Rename or remove it, or name $NAME:code-reviewer where" \
        "the working agreement asks for the review."
    fi
  done
done <<EOF
$FOLDERS
${HOME:-/nonexistent}
EOF
[ "$found" = 1 ] || ok "agent: no code-reviewer beside $NAME:code-reviewer"

# --- Paths file ---
# usable and the shape test are plan-recovery.sh's, so what this reports is what that ignores.
PATHS="$ROOT/.claude/minnel.json"
DOD_DEFAULT=.claude/rules/definition-of-done.md
DOD=$DOD_DEFAULT
if [ ! -f "$PATHS" ]; then
  :
elif [ -z "$HAVE_JQ" ]; then
  skip "paths file: .claude/minnel.json is read with jq, which is not on PATH"
elif ! jq -es 'length == 1 and (.[0] | type) == "object"' "$PATHS" >/dev/null 2>&1; then
  warn "paths file: .claude/minnel.json is not one JSON object, so every default path applies." \
    "Correct it, or delete it to use the defaults."
else
  # One line per entry: known or not, usable or not, the key, and the path to use or the value.
  ENTRIES=$(jq -rs 'def usable: strings | select(test("[^A-Za-z0-9._/ -]") | not)
      | select(startswith("/") | not) | split("/") | select(index("..") | not)
      | map(select(. != "" and . != ".")) | join("/")
      | select(test("^ | $") | not) | select(test("[^./ ]"));
    .[0] | to_entries[] | ([.value | usable] | first) as $path
    | if .key | IN("definitionOfDone", "backlog", "plans", "planPointer", "changelog") | not
      then "unknown \(.key | tojson)"
      elif $path == null then "ignored \(.key) \(.value | tojson)"
      else "path \(.key) \($path)" end' "$PATHS" 2>/dev/null)
  bad=
  while read -r kind key value; do
    case "$kind" in
      unknown) bad=1; warn "paths file: .claude/minnel.json has an unknown key, $key${value:+ $value}. The keys" \
        "are definitionOfDone, backlog, plans, planPointer and changelog." ;;
      ignored) bad=1; warn "paths file: $key in .claude/minnel.json is $value, so the default applies. Give a" \
        "path relative to the project, with no .., no space at either end, and only letters, digits," \
        "spaces and . _ / -." ;;
      path) if [ "$key" = definitionOfDone ]; then DOD=$value   # reported below
        elif [ "$key" = plans ] && [ -d "$ROOT/$value" ]; then :
        elif [ "$key" != plans ] && [ -f "$ROOT/$value" ]; then :
        else bad=1; warn "paths file: .claude/minnel.json sets $key to $value, which doesn't exist." \
          "Correct the path, or remove the key to use the default."; fi ;;
    esac
  done <<EOT
$ENTRIES
EOT
  [ -n "$bad" ] || ok "paths file: .claude/minnel.json"
fi

# --- Definition of Done and working agreement ---
heading_in() { # pattern — true when a CLAUDE.md or .claude/CLAUDE.md in FOLDERS has the heading
  while IFS= read -r d; do
    grep -Eqi "^#+[[:space:]]+$1" "$d/CLAUDE.md" "$d/.claude/CLAUDE.md" 2>/dev/null && return
  done <<EOF
$FOLDERS
EOF
  return 1
}
rule() { # name — prints the path of the nearest .claude/rules/<name> in FOLDERS, if any
  while IFS= read -r d; do
    [ -f "$d/.claude/rules/$1" ] && { printf '%s' "$d/.claude/rules/$1"; return; }
  done <<EOF
$FOLDERS
EOF
}
DOD_ABOVE=$(rule definition-of-done.md)
if [ -f "$ROOT/$DOD" ]; then
  ok "Definition of Done: $DOD"
elif [ "$DOD" != "$DOD_DEFAULT" ]; then
  warn "Definition of Done: .claude/minnel.json names $DOD, which doesn't exist." \
    "Correct the path, or remove definitionOfDone to use $DOD_DEFAULT."
elif [ -n "$DOD_ABOVE" ]; then
  ok "Definition of Done: $(show "$DOD_ABOVE")"
elif heading_in 'definition of done'; then
  ok "Definition of Done: a section in CLAUDE.md"
else
  warn "Definition of Done: not found. /$NAME:accept and the reviewer check against" \
    ".claude/rules/definition-of-done.md; /$NAME:scaffold writes one."
fi
WA=$(rule working-agreement.md)
if [ -n "$WA" ]; then
  if frontmatter_has "$WA" '^paths:'; then
    warn "working agreement: $(show "$WA") has a paths: line, so it loads only" \
      "when Claude reads a matching file. Remove the line so it loads every session."
  else
    ok "working agreement: $(show "$WA")"
  fi
elif heading_in 'working agreement'; then
  ok "working agreement: a section in CLAUDE.md"
else
  warn "working agreement: not found in .claude/rules/working-agreement.md or CLAUDE.md." \
    "/$NAME:scaffold writes one into CLAUDE.md."
fi

# --- Agent memory committed with the branch ---
if ! git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  skip "agent memory: the project is not a git repository"
elif git -C "$ROOT" check-ignore -q .claude/agent-memory/x.md 2>/dev/null; then
  warn "agent memory: git ignores .claude/agent-memory/, so the reviewer's notes can't be committed," \
    "and a worktree's are lost when it is removed. Remove the ignore rule."
else
  ok "agent memory: .claude/agent-memory/ is not ignored"
fi

# --- jq ---
if [ -n "$HAVE_JQ" ]; then
  ok "jq: on PATH"
else
  warn "jq: not on PATH. The guards read tool input with jq, and without it they let every call" \
    "through. Install jq."
fi
exit 0
