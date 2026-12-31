#!/bin/sh
# Runs guards.sh and commit-msg.sh once with each awk installed here (awk, mawk, gawk), putting
# each first on PATH as "awk", as the guards CI workflow does for mawk and gawk. The awks run at the
# same time, and their results print in that order once all have finished. An awk that isn't
# installed is named and skipped, so a pass covers only the awks it lists. A suite's own "skip"
# lines follow its awk's result: those cases didn't run. Exits 1 if any run fails.
# The suites run with SIGPIPE ignored, as every step on a GitHub Actions runner does: a script
# that writes to a pipe whose reader has left then prints an error, where it would otherwise die
# quietly and the fault would show only on CI.
# Run from anywhere: plugin/scripts/tests/all-awks.sh
CDPATH= cd -- "$(dirname -- "$0")" || exit 1
tmp=$(mktemp -d) || exit 1
pids=
# A background run ignores Ctrl-C, so stop each one before its folder goes.
stop() { [ -z "$pids" ] || { kill $pids; wait $pids; } 2>/dev/null; }
trap 'rm -rf "$tmp"' EXIT   # -f: git's objects are read-only, and rm asks about each at a terminal
trap 'stop; exit 130' INT; trap 'stop; exit 143' TERM   # dash runs EXIT only on a normal exit
trap '' PIPE                                # the suites and the scripts they run inherit it
fail=0
# suites <awk>: both suites under one awk, output and exit code left in its folder. Each suite is a
# child to wait for, so that a TERM reaches it at once.
suites() {
  suite=; trap 'kill "$suite" 2>/dev/null; wait "$suite" 2>/dev/null; exit 143' TERM
  rc=0; PATH="$tmp/$1:$PATH"; TMPDIR="$tmp/$1/tmp"; export PATH TMPDIR
  for s in guards.sh commit-msg.sh; do
    "./$s" >> "$tmp/$1/out" 2>&1 & suite=$!
    wait "$suite" || rc=1
  done
  echo "$rc" > "$tmp/$1/rc"
}
for a in awk mawk gawk; do
  path=$(command -v "$a") || continue
  mkdir -p "$tmp/$a/tmp" && ln -s "$path" "$tmp/$a/awk" || continue
  suites "$a" & pids="$pids $!"
done
wait
for a in awk mawk gawk; do
  command -v "$a" >/dev/null || { echo "skip $a: not installed"; continue; }
  [ -L "$tmp/$a/awk" ] || { echo "FAIL $a: could not link it"; fail=1; continue; }
  version=$(PATH="$tmp/$a:$PATH" awk --version 2>/dev/null | head -n 1)
  [ -n "$version" ] || version=$(PATH="$tmp/$a:$PATH" awk -W version 2>/dev/null | head -n 1)
  if [ "$(cat "$tmp/$a/rc" 2>/dev/null)" = 0 ]; then
    echo "ok   $a (${version:-version unknown}): $(grep -c '^ok' "$tmp/$a/out") cases"
  else
    grep '^FAIL' "$tmp/$a/out" || tail -n 3 "$tmp/$a/out"
    echo "FAIL $a (${version:-version unknown})"; fail=1
  fi
  grep '^skip' "$tmp/$a/out"
done
exit $fail
