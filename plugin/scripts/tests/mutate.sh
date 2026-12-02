#!/bin/sh
# Mutation check for the plugin's scripts: shows whether a test case notices when a behaviour is
# removed, as the Definition of Done's Plugin item asks. For each OLD NEW pair it copies plugin/ to
# a throwaway folder, replaces OLD with NEW in FILE there, and runs the suite that covers FILE on
# the copy: commit-msg.sh for the scaffold's commit-msg hook, guards.sh for everything else.
#   caught    a case failed, so the suite covers the line
#   survived  every case passed: nothing pins what OLD did
# The working tree is never changed, so it can run while you edit. The suite runs once unchanged
# first; if it fails there, every mutant would look caught, so nothing else runs.
#
# Usage: plugin/scripts/tests/mutate.sh FILE OLD NEW [OLD NEW]...
#   FILE is relative to plugin/ (scripts/check-hook.sh). OLD and NEW are fixed strings, not
#   patterns, and OLD must appear exactly once in FILE. NEW may be empty, to delete OLD.
# Exits 0 when every mutant is caught, 1 when one survives, 2 on a usage error, an OLD that doesn't
# appear exactly once, or a suite that fails unchanged.
# POSIX sh with awk; the suites need what they always need (bash, jq, git).

usage() { echo "usage: mutate.sh FILE OLD NEW [OLD NEW]..." >&2; exit 2; }
[ $# -ge 3 ] && [ $((($# - 1) % 2)) -eq 0 ] || usage
CDPATH= cd -- "$(dirname -- "$0")/../.." || exit 2
file=$1; shift
[ -f "$file" ] || { printf 'mutate.sh: no such file under plugin/: %s\n' "$file" >&2; exit 2; }
case "$file" in
  skills/scaffold/templates/commit-msg) suite=scripts/tests/commit-msg.sh ;;
  *) suite=scripts/tests/guards.sh ;;
esac
tmp=$(mktemp -d) || exit 2
trap 'rm -r "$tmp"' EXIT
trap 'exit 130' INT; trap 'exit 143' TERM   # dash runs the EXIT trap only on a normal exit

copy() { mkdir "$tmp/$1" && cp -R . "$tmp/$1/plugin"; }
run() { "$tmp/$1/plugin/$suite" >/dev/null 2>&1; }
label() { printf '%s -> %s' "$1" "$2" | tr '\n' ' ' | cut -c1-100; }
replace() { # OLD NEW: FILE with OLD replaced by NEW, on stdout; exit 3 unless OLD appears once
  OLD=$1 NEW=$2 awk 'BEGIN { old = ENVIRON["OLD"]; new = ENVIRON["NEW"]; if (old == "") exit 3 }
    { s = s $0 "\n" }
    END { t = s; c = 0
      while ((i = index(t, old)) > 0) { c++; t = substr(t, i + length(old)) }
      if (c != 1) exit 3
      i = index(s, old); printf "%s%s%s", substr(s, 1, i - 1), new, substr(s, i + length(old)) }' \
    "$file"
}

# Check every OLD before the first suite run, so a typo doesn't wait behind one.
i=1
while [ "$i" -lt $# ]; do
  eval "o=\${$i} w=\${$((i + 1))}"
  replace "$o" "$w" > /dev/null || {
    printf 'error     %s: OLD must appear exactly once in %s\n' "$(label "$o" "$w")" "$file"; exit 2; }
  i=$((i + 2))
done

copy base || exit 2
run base || { printf 'mutate.sh: %s fails with no mutation; fix that first\n' "$suite" >&2; exit 2; }

status=0 n=0
while [ $# -ge 2 ]; do
  n=$((n + 1))
  copy "$n" && replace "$1" "$2" > "$tmp/$n/plugin/$file" || exit 2
  if run "$n"; then printf 'survived  %s\n' "$(label "$1" "$2")"; status=1
  else printf 'caught    %s\n' "$(label "$1" "$2")"; fi
  rm -r "$tmp/$n"
  shift 2
done
exit $status
