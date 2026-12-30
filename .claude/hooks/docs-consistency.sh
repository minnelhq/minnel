#!/usr/bin/env bash
# docs-consistency.sh — PostToolUse hook (matcher: Edit|Write|MultiEdit).
#
# Catches, at edit time, nine defect classes the code-reviewer keeps finding by
# hand in the product docs, one named check each (released changelog entries call
# the first eight Checks A to H, in this order):
#   cross-reference check: dangling cross-references — a §N or "Appendix X" that
#      points at no real heading (sections validated against methodology.md,
#      appendices against docs/appendices/*.md);
#   spelling check: US spellings — the house style is British (-ise); a curated,
#      exact-word list flags the unambiguous American forms;
#   repo-link check: broken intra-repo links — a [text](path) whose target file does
#      not exist, resolved relative to the edited file (fenced code blocks skipped);
#   date-format check: non-ISO dates — the repo's date format is ISO YYYY-MM-DD, so
#      a numeric d/m/y or m/d/y date, a slashed or unpadded y/m/d date, a written
#      date and, on a "Last updated" line, a dotted date or a month and year are
#      flagged (fenced code blocks skipped, as for the repo-link check);
#   drift check: appendix–plugin drift — each pair in the PAIRS table below must
#      match once the intended differences are normalised away. Plugin files with
#      no row (helper scripts the appendices only name, plugin-only scripts and
#      skills, the tests) aren't compared;
#   last-updated check: a stale "Last updated" line — an edited doc whose "Last
#      updated YYYY-MM-DD" is older than today's date, or under --changed, with no
#      uncommitted edit, than its last commit's (backtick-fenced code blocks skipped);
#   line-length check: an over-long line in a hard-wrapped file — over 100 columns
#      in CHANGELOG.md, CONTRIBUTING.md, README.md, plugin/README.md, docs/index.md,
#      docs/worked-example.md, docs/backlog.md or a live plan (backtick-fenced code
#      blocks and table rows skipped);
#   ignored-path check: a tracked file naming a gitignored path — a docs/... path
#      that git ignores, or that sits in a folder git ignores. Private notes stay
#      unnamed in tracked files, and reading the ignore rules keeps this script from
#      naming them too; and
#   bare-number check: a section number used as a noun — a §N outside parentheses,
#      where .claude/rules/name-before-number.md asks for the section's name first
#      and its number after it as a pointer (headings, table rows, code spans and
#      backtick-fenced code blocks skipped).
#
# The edited file arrives as .tool_input.file_path in the JSON on stdin (the
# field is identical for Edit, Write and MultiEdit). PostToolUse runs after the
# edit, so it cannot block; exit 2 surfaces findings to Claude as actionable
# feedback. Exit 0 when the file is clean or out of scope.
#
# By hand, before a review or a merge: docs-consistency.sh --changed <base>
# reads every file that differs from the merge base of <base> and HEAD, in the checkout
# of the current directory: committed, uncommitted and untracked (not ignored). An edit
# made through Bash never reaches the hook, so this is what covers it. It prints each
# file with the checks that ran on it, or that none covers it, then the counts. Exit 0
# with no findings, 1 with some, 2 when it couldn't run. A deleted file the drift check
# watches gets that check; any other is counted, not read, and a link to a deleted file
# from one the branch didn't change goes unseen here. So does a file the branch untracked
# and ignored but left on disk: it is neither read nor counted. Run with no input and no
# option, it says so and exits 1, so an empty run can't pass for a clean one.
#
# Scope: docs/**/*.md (except gitignored files and docs/plans/), README.md,
# CONTRIBUTING.md, CHANGELOG.md, templates/*.md. The drift check also runs on
# edits under plugin/ (any file type), and only the drift, line-length and
# ignored-path checks run there. Only the ignored-path check runs on CLAUDE.md and
# the Markdown under .claude/ (rules, skills, agents and the reviewer's memory
# notes, which the reviewer writes and which are committed): quoted config and
# tool names there trip the spelling list. docs/plans/ gets the ignored-path check
# on any plan and the line-length and bare-number checks on a live one, since plans
# and meta-docs legitimately discuss references that don't resolve yet. The
# bare-number check reads only the Unreleased section of CHANGELOG.md and skips
# docs/design/: a released entry and an ADR's body stay as written. Out:
# LICENSE/NOTICE (intentionally American), non-Markdown outside plugin/.
#
# Root: CLAUDE_PROJECT_DIR, unless the edited file sits in another worktree of the same
# repository; then that worktree. A desktop-app worktree session, or one that entered a
# worktree with EnterWorktree, points CLAUDE_PROJECT_DIR at the main checkout, and the edits it
# checks are in the worktree.
#
# Known limitations: (1) runs per-file — a single batch that adds "## 11." to
# methodology.md *and* a §11 reference elsewhere may flag the reference until
# methodology.md's own edit lands; a re-edit clears it. (2) The cross-reference check matches the
# singular "Appendix X"; plural "Appendices A & C" forms are skipped (safe
# under-flagging, not a block). (3) The repo-link check resolves only inline [text](path)
# links to relative paths; reference-style links, absolute "/..." paths, scheme
# links (anything with a colon), and links inside fenced code blocks are not checked.
# (4) The drift check compares only the artefact itself: the prose the scaffold wraps around
# the Appendix D and G skeletons, and Appendix H's example versions, are never compared.
# (5) In a desktop-app or EnterWorktree session Claude Code runs the main checkout's copy of
# this script, so a change to it, and to its PAIRS table, takes effect only once the main
# checkout has it: until then a branch that renames a paired file sees "missing" drift.
# (6) The root switch falls back to the old skip, silently, for a file reached through a
# symlinked path and under git older than 2.31 (no --path-format).
# (7) The ignored-path check reads only paths with docs/ as a component (relative, ./ or ../, or
# absolute); a path that doesn't pass through docs/, such as a link written from inside
# docs/ as local/notes.md, is not checked. In a clone without the ignored folder, its bare
# name isn't flagged: a folder-only ignore rule matches a missing path only below it.
# (8) The bare-number check counts parentheses and backticks through a paragraph or a list
# item, so one left open hides a bare §N after it until the paragraph or item ends. It reads
# a §N in quotation marks as bare: write a quoted example as a code span.
#
# POSIX sh only (no process substitution, no arrays), so a lost exec bit that
# routes this through /bin/sh still parses and runs rather than failing closed.

set -u

USAGE="usage: docs-consistency.sh --changed <base>   (as a hook, the edit's JSON on stdin)"
cannot() { printf 'docs-consistency: %s\n' "$1" >&2; exit 2; }

drift_watched() { # rel path: true when the drift check covers it
  case "$1" in
    docs/appendices/*|plugin/*|templates/CLAUDE.template.md|templates/architecture.template.md) return 0 ;;
  esac
  return 1
}

# --- By hand: every file a branch changed ---
# Runs this script once for each file, as --one, so the report comes from the same gates.
changed() { # base
  [ -n "$1" ] || cannot "--changed needs a base. $USAGE"
  TOP=$(git rev-parse --show-toplevel 2>/dev/null) || cannot "not in a git repository"
  base=$(git rev-parse -q --verify "$1^{commit}" 2>/dev/null) ||
    cannot "$1 is not a commit"
  base=$(git merge-base "$base" HEAD 2>/dev/null) || cannot "$1 and HEAD share no commit"
  # The working tree against the base, so committed and uncommitted edits both count.
  names() { # diff filter
    git -C "$TOP" -c core.quotePath=false diff --no-renames --name-only \
      "--diff-filter=$1" "$base" --
  }
  files=$(names d && git -C "$TOP" -c core.quotePath=false ls-files --others --exclude-standard) ||
    cannot "git could not list the changed files"
  files=$(printf '%s\n' "$files" | sort)
  gone=$(names D) || cannot "git could not list the deleted files"
  read=0; clean=0; found=0; uncovered=0; deleted=0
  report_one() { # path, date due: prints its report and counts it
    read=$((read + 1))
    one=$(sh "$0" --one "$TOP" "$1" "$2")
    case "$one" in
      "ok "*)   clean=$((clean + 1)) ;;
      "FAIL "*) found=$((found + 1)) ;;
      "none "*) uncovered=$((uncovered + 1)) ;;
      *)        cannot "the check of $1 did not finish" ;;
    esac
    printf '%s\n' "$one"
  }
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    # With no uncommitted edit, "Last updated" is due on the day of the last commit, not today:
    # a branch checked the day after its last edit would fail otherwise.
    day=""
    [ -n "$(git -C "$TOP" status --porcelain -- ":(literal)$f")" ] ||
      day=$(git -C "$TOP" log -1 --format=%as -- ":(literal)$f")
    report_one "$f" "$day"
  done <<EOF
$files
EOF
  while IFS= read -r f; do
    [ -n "$f" ] && [ ! -e "$TOP/$f" ] || continue
    # Deleting one half of an appendix and plugin pair is drift, with no file left to read.
    if drift_watched "$f"; then report_one "$f" ""; else deleted=$((deleted + 1)); fi
  done <<EOF
$gone
EOF
  printf 'docs-consistency: read %s files: %s ok, %s with findings, %s covered by no check; %s deleted, not read\n' \
    "$read" "$clean" "$found" "$uncovered" "$deleted"
  [ "$found" = 0 ] || exit 1
  exit 0
}

REPORT=""; TODAY=""
case "${1:-}" in
  "") ;;
  --changed) changed "${2:-}" ;;
  --one) REPORT=1 ;;             # internal, run by --changed: root, path in it, date due
  *) cannot "unknown option $1. $USAGE" ;;
esac

ran=""                           # the checks run on this file, for --changed to name
ran() { ran="$ran${ran:+, }$1"; }
finish() { # findings, advice: prints them as the hook or the report does, and exits
  if [ -n "$REPORT" ]; then
    if [ -z "$ran" ]; then printf 'none  %s: no check covers it\n' "$REL"
    elif [ -n "$1" ]; then printf 'FAIL  %s: %s\n' "$REL" "$ran"; printf '%b' "$1"
    else printf 'ok    %s: %s\n' "$REL" "$ran"; fi
    exit 0
  fi
  [ -n "$1" ] || exit 0
  { printf 'docs-consistency: issues in %s:\n' "$REL"; printf '%b' "$1"
    [ -z "${2:-}" ] || printf '%s\n' "$2"; } >&2
  exit 2
}
out_of_scope() { ran=""; finish ""; }

if [ -n "$REPORT" ]; then
  ROOT=$2; REL=$3; TODAY=$4; FILE=$ROOT/$REL
  # Not a file: deleted, a submodule, a nested repository or a dangling symlink.
  [ -f "$FILE" ] || drift_watched "$REL" || out_of_scope
else
ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"

INPUT=""
[ -t 0 ] || INPUT=$(cat)
[ -n "$INPUT" ] || { echo "docs-consistency: no input, so nothing was checked. $USAGE" >&2; exit 1; }

# jq parses the hook payload; without it the hook is a no-op rather than a block.
command -v jq >/dev/null 2>&1 || exit 0
FILE=$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty')
[ -n "$FILE" ] || exit 0
[ -f "$FILE" ] || exit 0

# Check the edited file against its own checkout when that checkout is a worktree of the same
# repository. In a worktree session started from the desktop app, or after EnterWorktree,
# Claude Code runs this hook from the main checkout and sets CLAUDE_PROJECT_DIR to it, so
# without this every file in .claude/worktrees/<name>/ would look like it sits under .claude/
# and be skipped.
FILE_ROOT=$(git -C "$(dirname "$FILE")" rev-parse --show-toplevel 2>/dev/null) || FILE_ROOT=""
if [ -n "$FILE_ROOT" ] && [ "$FILE_ROOT" != "$ROOT" ]; then
  case "$FILE" in
    "$FILE_ROOT"/*)
      FILE_COMMON=$(git -C "$FILE_ROOT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
      ROOT_COMMON=$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
      [ -n "$FILE_COMMON" ] && [ "$FILE_COMMON" = "$ROOT_COMMON" ] && ROOT="$FILE_ROOT"
      ;;
  esac
fi

# Path relative to repo root, for scope matching.
case "$FILE" in
  "$ROOT"/*) REL="${FILE#"$ROOT"/}" ;;
  /*)        exit 0 ;;            # absolute path outside the repo — ignore
  *)         REL="$FILE" ;;
esac
fi

# --- Drift check: appendix–plugin drift (runs before the Markdown-only gate) ---
# Each PAIRS row: left file | left part | left normaliser | right file | right part |
# right normaliser | label. A part is "whole" or a marker: the first fenced block after
# the first line containing the marker. Normalisers remove the intended differences:
#   drop_hooks       B's frontmatter hooks: block (plugin agents ignore it)
#   drop_plugin_settings  the guards' plugin settings blocks
#   head_unreleased  Appendix H up to [Unreleased] (the template drops the examples)
# The rituals (Appendices J to N, P and R) have none: each appendix copy is the plugin's
# SKILL.md, frontmatter included. Blank-line runs are squeezed on both sides. Every pair is
# compared on each relevant edit, so a change to either side surfaces the drift. Each plugin
# skill must also keep disable-model-invocation: true, which the docs promise, except the ones
# Claude may run (accept per §10, doctor and premerge per docs/plugin.md), named in
# CLAUDE_RUN_SKILLS.
CLAUDE_RUN_SKILLS=" accept doctor premerge "
fence_part() { # file marker
  if [ "$2" = whole ]; then cat "$1"; return; fi
  awk -v m="$2" '!found { if (index($0, m)) found = 1; next }
    /^```/ { if (inb) exit; inb = 1; next }
    inb { print }' "$1"
}
normalise() { # mode, stdin
  case "$1" in
    drop_hooks)      awk '/^hooks:/ { d = 1; next } d && /^[^ ]/ { d = 0 } !d' ;;
    drop_plugin_settings) awk '/^# Plugin settings:/ { d = 1 } !d { print } d && /^# End of plugin settings\./ { d = 0 }' ;;
    head_unreleased) awk '{ print } /^## \[Unreleased\]/ { exit }' ;;
    *)               cat ;;
  esac | awk 'NF || !b { print } { b = !NF }'
}
check_drift() {
  drift_out=""
  while IFS='|' read -r lf lp ln rf rp rn label; do
    [ -n "$lf" ] || continue
    if [ ! -f "$ROOT/$lf" ] || [ ! -f "$ROOT/$rf" ]; then
      drift_out="${drift_out}  drift: ${label} — missing ${lf} or ${rf}\n"; continue
    fi
    left=$(fence_part "$ROOT/$lf" "$lp" | normalise "$ln")
    right=$(fence_part "$ROOT/$rf" "$rp" | normalise "$rn")
    if [ -z "$left" ] || [ -z "$right" ]; then  # a moved marker must not pass as empty == empty
      drift_out="${drift_out}  drift: ${label} — nothing extracted from ${lf} or ${rf}; check the PAIRS marker\n"; continue
    fi
    [ "$left" = "$right" ] || drift_out="${drift_out}  drift: ${label} — ${lf} and ${rf} differ; change both together\n"
  done <<'PAIRS'
docs/appendices/subagents.md|`.claude/agents/code-reviewer.md`|-|plugin/agents/code-reviewer.md|whole|-|Appendix A
docs/appendices/subagents.md|`.claude/agents/test-writer.md`|drop_hooks|plugin/agents/test-writer.md|whole|-|Appendix B
docs/appendices/hooks.md|`.claude/hooks/bash-guard.sh`|-|plugin/scripts/bash-guard.sh|whole|drop_plugin_settings|Appendix C bash-guard
docs/appendices/hooks.md|`.claude/hooks/git-guard.sh`|-|plugin/scripts/git-guard.sh|whole|drop_plugin_settings|Appendix C git-guard
docs/appendices/hooks.md|`.claude/hooks/command-segments.awk`|-|plugin/scripts/command-segments.awk|whole|-|Appendix C command-segments
docs/appendices/hooks.md|## Appendix Q|-|plugin/skills/scaffold/templates/commit-msg|whole|-|Appendix Q
docs/appendices/skeletons.md|## Appendix D|-|plugin/skills/scaffold/templates/plans-README.md|Skeleton:|-|Appendix D
docs/appendices/skeletons.md|## Appendix E|-|plugin/skills/scaffold/templates/definition-of-done.md|whole|-|Appendix E
docs/appendices/skeletons.md|## Appendix F|-|plugin/skills/scaffold/templates/backlog.md|whole|-|Appendix F
docs/appendices/skeletons.md|## Appendix G|-|plugin/skills/scaffold/templates/design-README.md|Skeleton:|-|Appendix G
docs/appendices/skeletons.md|## Appendix H|head_unreleased|plugin/skills/scaffold/templates/CHANGELOG.md|whole|-|Appendix H
docs/appendices/skills.md|`.claude/skills/plan/SKILL.md`|-|plugin/skills/plan/SKILL.md|whole|-|Appendix J
docs/appendices/skills.md|`.claude/skills/accept/SKILL.md`|-|plugin/skills/accept/SKILL.md|whole|-|Appendix K
docs/appendices/skills.md|`.claude/skills/retro/SKILL.md`|-|plugin/skills/retro/SKILL.md|whole|-|Appendix L
docs/appendices/skills.md|`.claude/skills/release/SKILL.md`|-|plugin/skills/release/SKILL.md|whole|-|Appendix M
docs/appendices/skills.md|`.claude/skills/wrap/SKILL.md`|-|plugin/skills/wrap/SKILL.md|whole|-|Appendix N
docs/appendices/skills.md|`.claude/skills/triage/SKILL.md`|-|plugin/skills/triage/SKILL.md|whole|-|Appendix P
docs/appendices/skills.md|`.claude/skills/premerge/SKILL.md`|-|plugin/skills/premerge/SKILL.md|whole|-|Appendix R
templates/CLAUDE.template.md|whole|-|plugin/skills/scaffold/templates/CLAUDE.md|whole|-|CLAUDE template
templates/architecture.template.md|whole|-|plugin/skills/scaffold/templates/architecture.md|whole|-|architecture template
PAIRS
  for sk in "$ROOT"/plugin/skills/*/SKILL.md; do  # every plugin skill, frontmatter only
    [ -f "$sk" ] || continue
    sk_name=${sk%/SKILL.md}; sk_name=${sk_name##*/}
    case "$CLAUDE_RUN_SKILLS" in *" $sk_name "*) continue ;; esac
    awk 'NR == 1 && /^---$/ { fm = 1; next } fm && /^---$/ { exit } fm && /^disable-model-invocation: true$/ { found = 1 }
      END { exit !found }' "$sk" ||
      drift_out="${drift_out}  drift: ${sk#"$ROOT"/} lacks disable-model-invocation: true in its frontmatter\n"
  done
}
if [ ! -f "$FILE" ]; then        # only under --changed: a deleted file has nothing else to check
  if [ -d "$ROOT/plugin" ]; then ran drift; check_drift; finish "$drift_out"; fi
  out_of_scope
fi

# --- Line-length check: no line over 100 columns in the hard-wrapped files ---
# These files wrap at 100 columns; swapping a sentence in without reflowing leaves a
# spliced line far longer than its neighbours. The narrative docs keep one paragraph
# per line, so they are out of scope. awk runs in the C locale and drops UTF-8
# continuation bytes before measuring, so an em-dash counts as one column in every
# awk. Backtick-fenced blocks and table rows are skipped.
LINE_MAX=100
hard_wrapped() { # rel path
  case "$1" in
    docs/plans/archive/*) return 1 ;;
    CHANGELOG.md|CONTRIBUTING.md|README.md|plugin/README.md|docs/index.md|docs/worked-example.md|docs/backlog.md|docs/plans/*.md) return 0 ;;
  esac
  return 1
}
check_line_length() { # prints one finding per line
  LC_ALL=C awk -v max="$LINE_MAX" '
    /^[[:space:]]*```/ { f = !f; next }
    f || /^[[:space:]]*\|/ { next }
    { s = $0; gsub(/[\200-\277]/, "", s)
      if (length(s) > max) printf "  %d-column line, over %d — reflow the paragraph (line %d)\n", length(s), max, NR }' "$FILE"
}
# --- Bare-number check: a section is named before its number ---
# .claude/rules/name-before-number.md: "the retro (§8)", never "as §8 says". A §N counts as
# a pointer when it sits inside parentheses, which may open on an earlier line of the same
# paragraph or list item; so may a code span. A blank line, a line of only ">", a heading
# ("#" marks, then a space or the line's end), a table row or a fence ends the paragraph.
# "-", "*" or "+" starts a list item anywhere. A number with a full stop starts one at the
# start of a block, or after another item when it is indented no deeper than that item's
# marker or is "1.", since a wrapped sentence can begin "2026. See". GitHub also starts one
# at a number indented less than the item's text, and at "1." inside a paragraph: both read
# as prose here, which hides a bare §N only while a parenthesis or code span is open. Given
# 1, it reads only from "## [Unreleased]" to the next "## [" heading. awk runs in the C
# locale, where § is the two bytes \302\247.
check_bare_number() { # 1 for the changelog, else empty; prints one finding per line
  LC_ALL=C awk -v unrel="$1" '
    function ends() { depth = 0; code = 0; item = 0; blank = 1 }   # a block ends here
    function indent() { match($0, /[^[:space:]]/); return RSTART - 1 }
    BEGIN { blank = 1 }
    /^[[:space:]]*```/ { f = !f; ends(); next }
    f { next }
    /^[[:space:]>]*$/ { ends(); next }
    unrel && /^## \[/ { on = ($0 ~ /^## \[Unreleased\]/) }
    unrel && !on { next }
    /^#+[[:space:]]/ || /^#+$/ || /^[[:space:]]*\|/ { ends(); next }
    /^[[:space:]]*[-*+][[:space:]]/ || (/^[[:space:]]*[0-9]+\.[[:space:]]/ &&
        (blank || (item && (indent() <= at || /^[[:space:]]*1\.[[:space:]]/)))) {
      depth = 0; code = 0; item = 1; at = indent() }
    { blank = 0; hit = ""; n = length($0)
      for (i = 1; i <= n; i++) { c = substr($0, i, 1)   # the whole line, so the counts stay right
        if (c == "`") code = !code
        else if (code) continue
        else if (c == "(") depth++
        else if (c == ")") { if (depth > 0) depth-- }
        else if (c == "\302" && !depth && !hit && match(substr($0, i, 8), /^\302\247[0-9]+/))
          hit = substr($0, i, RLENGTH) }
      if (hit) printf "  %s used as a noun — name the section first, then its number in parentheses (line %d)\n", hit, NR }' "$FILE"
}
# --- Ignored-path check: no tracked file names a gitignored path ---
# A path counts as ignored when git ignores it or any folder above it: git refuses to
# answer for a path beyond a symlink (as a linked notes folder in a worktree is), but
# answers for the link itself. Fails open without git.
ignored() { # repo-relative path
  i_p=${1%/}
  while :; do
    git -C "$ROOT" check-ignore -q -- "$i_p" 2>/dev/null && return 0
    case "$i_p" in */*) i_p=${i_p%/*} ;; *) return 1 ;; esac
  done
}
check_ignored() {
  ignored_out=""
  command -v git >/dev/null 2>&1 || return 0
  ran ignored-path
  ignored_paths=$(grep -IoE '(^|[^A-Za-z0-9_-])docs/[A-Za-z0-9_./-]*[A-Za-z0-9_-]' "$FILE" 2>/dev/null |
    sed 's|^[^d]*||' | sort -u)
  while IFS= read -r ignored_p; do
    [ -n "$ignored_p" ] || continue
    ignored "$ignored_p" &&
      ignored_out="${ignored_out}  gitignored path named: ${ignored_p} — say it in general terms, or leave it out\n"
  done <<EOF
$ignored_paths
EOF
}

length_findings=""
if hard_wrapped "$REL"; then
  ran line-length
  length_out=$(check_line_length)
  [ -z "$length_out" ] || length_findings="${length_out}\n"
fi

case "$REL" in
  CLAUDE.md|.claude/*.md)        # only the ignored-path check runs on Claude's instructions, rules and memory
    command -v git >/dev/null 2>&1 && ignored "$REL" && out_of_scope
    check_ignored
    finish "$ignored_out" ;;
esac

drift_findings=""
if drift_watched "$REL" && [ -d "$ROOT/plugin" ]; then ran drift; check_drift; drift_findings=$drift_out; fi
case "$REL" in
  plugin/*)                      # only the drift, line-length and ignored-path checks apply to plugin files
    check_ignored
    finish "$drift_findings$length_findings$ignored_out" ;;
esac

# --- Scope gate (case globs match across '/', so docs/* spans subdirectories) ---
case "$REL" in
  *.md) ;;                       # Markdown only
  *)    out_of_scope ;;
esac
# Skip anything git ignores (local-only working notes live outside version
# control), keyed off git-ignore status rather than a hardcoded path. Fail open
# to the normal scope gate if git is absent or cannot answer — never block.
if command -v git >/dev/null 2>&1; then
  ignored "$REL" && out_of_scope
fi
case "$REL" in
  docs/plans/*)                  # plans/meta-docs legitimately discuss refs that don't resolve yet
    check_ignored                        # but name no ignored path, and live plans are hard-wrapped
    bare_findings=""
    case "$REL" in
      docs/plans/archive/*) ;;           # an archived plan stays as written
      *) ran bare-number; bare_out=$(check_bare_number "")
         [ -z "$bare_out" ] || bare_findings="${bare_out}\n" ;;
    esac
    finish "$length_findings$ignored_out$bare_findings" ;;
esac
case "$REL" in
  docs/*|README.md|CONTRIBUTING.md|CHANGELOG.md|templates/*) ;;
  *) out_of_scope ;;
esac

check_ignored
findings="$drift_findings$length_findings$ignored_out"

# --- Cross-reference check: §N / Appendix-X cross-references resolve to real headings ---
# Sections are defined in methodology.md; appendices live in docs/appendices/*.md.
# Each source is optional: if it can't be read, that half of the check is skipped
# (fail-open) rather than flagging every reference.
METH="$ROOT/docs/methodology.md"
APPENDIX_DIR="$ROOT/docs/appendices"

valid_sections=""
[ -r "$METH" ] && valid_sections=$(grep -oE '^## [0-9]+\.' "$METH" | grep -oE '[0-9]+' | sort -un)

valid_appendices=""
[ -d "$APPENDIX_DIR" ] && valid_appendices=$(grep -hoE '^## Appendix [A-Z]' "$APPENDIX_DIR"/*.md 2>/dev/null | grep -oE '[A-Z]$' | sort -u)

[ -z "$valid_sections$valid_appendices" ] || ran cross-reference
if [ -n "$valid_sections" ]; then
  for n in $(grep -oE '§[0-9]+' "$FILE" | grep -oE '[0-9]+' | sort -un); do
    if ! printf '%s\n' $valid_sections | grep -qx "$n"; then
      lines=$(grep -nE "§${n}([^0-9]|$)" "$FILE" | cut -d: -f1 | paste -sd ',' -)
      findings="${findings}  dangling reference §${n} — no such section (line ${lines})\n"
    fi
  done
fi

if [ -n "$valid_appendices" ]; then
  for L in $(grep -oE 'Appendix [A-Z]' "$FILE" | grep -oE '[A-Z]$' | sort -u); do
    if ! printf '%s\n' $valid_appendices | grep -qx "$L"; then
      lines=$(grep -nE "Appendix ${L}([^A-Z]|$)" "$FILE" | cut -d: -f1 | paste -sd ',' -)
      findings="${findings}  dangling reference Appendix ${L} — no such appendix (line ${lines})\n"
    fi
  done
fi

case "$REL" in
  docs/design/*) ;;              # an ADR's body stays as written
  *) ran bare-number
     case "$REL" in CHANGELOG.md) bare_out=$(check_bare_number 1) ;; *) bare_out=$(check_bare_number "") ;; esac
     [ -z "$bare_out" ] || findings="${findings}${bare_out}\n" ;;
esac

# --- Spelling check: US spellings (curated, unambiguous; exact-word match) ---
ran spelling
US='color|colors|behavior|behaviors|behavioral|center|centers|centered|organize|organizes|organized|organizing|organization|organizations|recognize|recognizes|recognized|recognizing|prioritize|prioritizes|prioritized|prioritization|summarize|summarizes|summarized|optimize|optimizes|optimized|optimization|standardize|standardized|specialize|specialized|normalize|normalized|analyze|analyzes|analyzed|customize|customized|customization|catalog|catalogs|favor|favors|honor|honors|labor|neighbor|neighbors|fulfill|fulfills|fulfillment|gray|artifact|artifacts|modeling|traveled|traveling|canceled|defense|offense'
us_hits=$(grep -noiE "\b(${US})\b" "$FILE" 2>/dev/null || true)
while IFS= read -r hit; do
  [ -n "$hit" ] || continue
  ln="${hit%%:*}"
  word="${hit#*:}"
  findings="${findings}  US spelling '${word}' — use British English (line ${ln})\n"
done <<EOF
$us_hits
EOF

# --- Repo-link check: intra-repo markdown links resolve to existing files ---
# Inline [text](path) / ![alt](path) whose target is a relative path must point at a
# file or directory that exists, resolved against the edited file's directory. Fenced
# code blocks are blanked first (line numbers preserved) so example links inside them
# aren't flagged — this is what lets the docs narrate dangling-link samples safely.
ran repo-link
DIR=$(dirname "$FILE")
stripped=$(awk '/^[[:space:]]*```/ { f = !f; print ""; next } { if (f) print ""; else print }' "$FILE")
link_hits=$(printf '%s\n' "$stripped" | grep -noE '\]\([^)]*\)' 2>/dev/null || true)
while IFS= read -r hit; do
  [ -n "$hit" ] || continue
  ln=${hit%%:*}
  target=${hit#*:}
  target=${target#"]("}          # strip leading ](
  target=${target%")"}           # strip trailing )
  target=${target%% *}           # drop any "title"
  target=${target%%#*}           # drop #fragment
  [ -n "$target" ] || continue
  case "$target" in
    /*|//*) continue ;;          # absolute / protocol-relative — out of scope
    *:*)    continue ;;          # any scheme (http:, mailto:, ...); colons don't occur in repo paths
  esac
  [ -e "$DIR/$target" ] || findings="${findings}  broken link '${target}' — no such file (line ${ln})\n"
done <<EOF
$link_hits
EOF

# --- Date-format check: dates are ISO YYYY-MM-DD ---
# Any other full date is ambiguous or off-style, so flag it:
#   - numeric day-month-year or month-day-year: with slashes and a 2- or 4-digit
#     year (5/11/2026, 25/11/26), or with hyphens and a 4-digit year (25-11-2026);
#   - year-first with slashes (2026/11/25), or with hyphens and an unpadded
#     month or day (2026-1-5);
#   - written dates (25 November 2026, 25th Nov 2026, Nov 25, 2026);
#   - on a "Last updated" line, a dotted date or a month and year (25.11.2026,
#     November 2026).
# A bare month and year in prose ("June 2026") is not a full date and passes.
# Dotted dates are flagged only on "Last updated" lines, since a version such as
# 0.7.10 reads as one; hyphenated numbers need a 4-digit year, so a range such as
# 10-12-14 passes. The numeric patterns are bounded so they don't match inside an
# ISO date, a version or a path. Known limits: month names are case-sensitive,
# and of two dates on one line only the first is reported. $stripped (from
# the repo-link check) blanks fenced code blocks, and the patterns are digits and month names
# only, so the "DD/MM/YYYY" format token never matches.
ran date-format
date_months='January|February|March|April|May|June|July|August|September|October|November|December|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sep|Sept|Oct|Nov|Dec'
date_re="(^|[^0-9A-Za-z.:/-])[0-9]{1,2}(/[0-9]{1,2}/([0-9]{4}|[0-9]{2})|-[0-9]{1,2}-[0-9]{4})(\$|[^0-9A-Za-z/-])"
date_re="${date_re}|(^|[^0-9A-Za-z.:/-])[0-9]{4}/[0-9]{1,2}/[0-9]{1,2}(\$|[^0-9/])"
date_re="${date_re}|(^|[^0-9A-Za-z.:/-])[0-9]{4}-([0-9]-[0-9]{1,2}|[0-9]{2}-[0-9])(\$|[^0-9])"
date_re="${date_re}|(^|[^0-9A-Za-z])[0-9]{1,2}(st|nd|rd|th)? (${date_months})\.?,? [0-9]{4}"
date_re="${date_re}|(^|[^A-Za-z])(${date_months})\.? [0-9]{1,2}(st|nd|rd|th)?,? [0-9]{4}"
date_re="${date_re}|Last updated ([0-9]{1,2}\.[0-9]{1,2}\.([0-9]{4}|[0-9]{2})(\$|[^0-9])|(${date_months})\.?,? [0-9]{4})"
date_hits=$(printf '%s\n' "$stripped" | grep -noE "$date_re" 2>/dev/null || true)
while IFS= read -r hit; do
  [ -n "$hit" ] || continue
  ln=${hit%%:*}
  date=$(printf '%s' "${hit#*:}" | sed -e 's/^Last updated //' -e 's/^[^0-9A-Za-z]*//' -e 's/[^0-9A-Za-z]*$//')
  findings="${findings}  non-ISO date '${date}' — use YYYY-MM-DD (line ${ln})\n"
done <<EOF
$date_hits
EOF

# --- Last-updated check: an edited doc's "Last updated" date is today's ---
# The narrative docs carry "Last updated YYYY-MM-DD" in their subtitle; editing one
# without moving the date has slipped past review more than once. ISO dates sort as
# strings, so the older of two sorts first. $stripped skips backtick-fenced blocks
# (not ~~~ fences or inline code). A date ahead of the local clock passes, since a doc
# dated in a later timezone can be. The finding says a spelling-only edit may keep it.
# TODAY is empty except under --changed, for a file with no uncommitted edit.
ran last-updated
today=${TODAY:-$(date +%Y-%m-%d)}
updated_hits=$(printf '%s\n' "$stripped" | grep -noE 'Last updated [0-9]{4}-[0-9]{2}-[0-9]{2}' 2>/dev/null || true)
while IFS= read -r hit; do
  [ -n "$hit" ] || continue
  ln=${hit%%:*}
  date=${hit##* }
  [ "$date" = "$today" ] && continue
  oldest=$(printf '%s\n%s\n' "$date" "$today" | sort | head -n 1)
  [ "$oldest" = "$date" ] || continue
  findings="${findings}  stale 'Last updated ${date}' — move it to ${today}, unless the edit only fixed spelling (line ${ln})\n"
done <<EOF
$updated_hits
EOF

finish "$findings" "Fix these, or proceed if a flag is a false positive. § refs must resolve to methodology.md sections and sit in parentheses after the section's name, Appendix refs to docs/appendices/ headings, and [text](path) links to existing files; prose is British English; dates are ISO YYYY-MM-DD, and an edited doc's \"Last updated\" line is today's; appendix copies match the plugin files they ship as; hard-wrapped files stay within ${LINE_MAX} columns; no tracked file names a gitignored path."
