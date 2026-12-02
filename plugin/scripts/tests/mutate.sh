#!/bin/sh
# Mutation check for the plugin's scripts: shows whether a test case notices when a behaviour is
# removed, as the Definition of Done's Plugin item asks. It copies plugin/ once to a throwaway
# folder, and for each OLD NEW pair makes a second copy from that one with OLD replaced by NEW in
# FILE, then runs the suite that covers FILE on it: commit-msg.sh for the scaffold's commit-msg
# hook, guards.sh for everything else.
#   caught    a case failed, so the suite covers the line
#   survived  every case passed: nothing pins what OLD did
# Every mutant comes from the first copy, so edits made to the working tree during a run don't
# reach it, and the working tree is never changed. The suite runs once unchanged first; if it
# fails there, every mutant would look caught, so nothing else runs. There is no time limit: a
# mutant that makes a script loop holds the run until you stop it.
#
# Usage: plugin/scripts/tests/mutate.sh FILE OLD NEW [OLD NEW]...
#   FILE is relative to plugin/ (scripts/check-hook.sh). OLD and NEW are fixed strings, not
#   patterns, and OLD must appear exactly once in FILE. NEW may be empty, to delete OLD. A file
#   that lacks a final newline gains one in the mutant.
# Exits 0 when every mutant is caught, 1 when one survives, 2 on a usage error, an OLD that doesn't
# appear exactly once, or a suite that fails unchanged.
# POSIX sh with awk; the suites need what they always need (bash, jq, git).

usage() { echo "usage: mutate.sh FILE OLD NEW [OLD NEW]..." >&2; exit 2; }
[ $# -ge 3 ] && [ $((($# - 1) % 2)) -eq 0 ] || usage
CDPATH= cd -- "$(dirname -- "$0")/../.." || exit 2
file=${1#./}; shift
case "$file" in
  /* | ..* | */..*) printf 'mutate.sh: FILE must be a path inside plugin/: %s\n' "$file" >&2; exit 2 ;;
esac
[ -f "$file" ] || { printf 'mutate.sh: no such file under plugin/: %s\n' "$file" >&2; exit 2; }
case "$file" in
  skills/scaffold/templates/commit-msg) suite=scripts/tests/commit-msg.sh ;;
  *) suite=scripts/tests/guards.sh ;;
esac
tmp=$(mktemp -d) || exit 2
trap 'rm -r "$tmp"' EXIT
trap 'exit 130' INT; trap 'exit 143' TERM   # dash runs the EXIT trap only on a normal exit

base=$tmp/base/plugin
mkdir "$tmp/base" && cp -R . "$base" || exit 2
run() { "$1/$suite" >/dev/null 2>&1; }
label() { printf '%s -> %s' "$1" "$2" | tr '\n' ' ' | cut -c1-100; }
replace() { # OLD NEW: the base copy of FILE with OLD replaced by NEW, on stdout; exit 3 unless
  # OLD appears exactly once
  OLD=$1 NEW=$2 awk 'BEGIN { old = ENVIRON["OLD"]; new = ENVIRON["NEW"]; if (old == "") exit 3 }
    { s = s $0 "\n" }
    END { t = s; c = 0
      while ((i = index(t, old)) > 0) { c++; t = substr(t, i + length(old)) }
      if (c != 1) exit 3
      i = index(s, old); printf "%s%s%s", substr(s, 1, i - 1), new, substr(s, i + length(old)) }' \
    "$base/$file"
}

# Check every OLD before the first suite run, so a typo doesn't wait behind one.
i=1
while [ "$i" -lt $# ]; do
  eval "o=\${$i} w=\${$((i + 1))}"
  replace "$o" "$w" > /dev/null || {
    printf 'error     %s: OLD must appear exactly once in %s\n' "$(label "$o" "$w")" "$file"; exit 2; }
  i=$((i + 2))
done

# The unchanged run gets a copy of its own, so nothing a suite leaves behind reaches a mutant.
mkdir "$tmp/0" && cp -R "$base" "$tmp/0/plugin" || exit 2
run "$tmp/0/plugin" ||
  { printf 'mutate.sh: %s fails with no mutation; fix that first\n' "$suite" >&2; exit 2; }
rm -r "$tmp/0"

rc=0 n=0
while [ $# -ge 2 ]; do
  n=$((n + 1)); m=$tmp/$n/plugin
  mkdir "$tmp/$n" && cp -R "$base" "$m" && replace "$1" "$2" > "$m/$file" ||
    { printf 'mutate.sh: could not build mutant %s\n' "$n" >&2; exit 2; }
  if run "$m"; then printf 'survived  %s\n' "$(label "$1" "$2")"; rc=1
  else printf 'caught    %s\n' "$(label "$1" "$2")"; fi
  rm -r "$tmp/$n"
  shift 2
done
exit $rc
