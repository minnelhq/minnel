#!/bin/bash
# Table-driven check of the plugin's guard scripts: feeds each a sample PreToolUse
# payload on stdin and compares the result: 2 blocks, 0 allows, and ask means exit 0 with a
# permissionDecision of "ask" on stdout, which prompts the user. The last sections run
# config-audit.sh, the read-only script /retro starts from, plan-recovery.sh, the SessionStart
# and PreCompact hook, doctor.sh, check-hook.sh, the PostToolUse check, and memory-folders.sh,
# which /minnel:vacuum starts from, against throwaway projects, and then added_in from
# mutate.py, the mutation runner, against the text of sample diffs, and its --added sweep's edits
# and mutants (mutations.py) against sample scripts and the plugin's own.
# Run from anywhere: plugin/scripts/tests/guards.sh. Run by another shell, it restarts under bash:
# dash can't parse the cases' bash quoting, and on macOS bash in POSIX mode (its sh, or
# POSIXLY_CORRECT set) expands the backslashes in the payloads' echo.
case ":${SHELLOPTS:-}:" in *:posix:*) posix=1 ;; *) posix= ;; esac
if { [ -z "${BASH_VERSION:-}" ] || [ -n "$posix" ]; } && [ -z "${MINNEL_GUARDS_REEXEC:-}" ]; then
  unset POSIXLY_CORRECT; MINNEL_GUARDS_REEXEC=1 exec bash "$0" "$@"
fi
CDPATH= cd -- "$(dirname -- "$0")/.." || exit 1
export CLAUDE_PROJECT_DIR=/proj
# git exports GIT_DIR to a hook or an alias, and it would win over the cd into each throwaway
# repository: the cases would then change the real one.
unset $(git rev-parse --local-env-vars)
# Test the defaults, not this project's settings.
unset MINNEL_GIT_GUARD_STAGING MINNEL_GIT_GUARD_COMMITS MINNEL_GIT_GUARD_PUSHES MINNEL_BASH_GUARD
unset MINNEL_PLAN_RECOVERY MINNEL_PLAN_POINTER MINNEL_CHECK_COMMAND
unset MINNEL_UPDATE_CHECK MINNEL_LATEST_VERSION CLAUDE_CODE_ENTRYPOINT CLAUDE_PLUGIN_DATA
# The throwaway repositories below ignore the caller's git config (commit signing, a global hook).
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
fail=0
# Throwaway folders go under $TMPDIR, named in the template because macOS's mktemp ignores it
# otherwise. mutate.sh points TMPDIR into its own run folder, so a suite it stops leaves nothing.
scratch() { local t=${TMPDIR:-/tmp}; mktemp -d "${t%/}/minnel-test.XXXXXX"; }

# MINNEL_GUARDS_ONLY names the scripts whose cases run, space-separated (config-audit.sh); unset,
# every case runs. mutate.sh sets it for a mutant of one script. Each script's section sits in an
# `if want ...; then` block, not re-indented, so the cases read as they did. Shared fixtures
# (the worktrees in wt_dir) are built outside the blocks. A name that matches no case fails.
only=${MINNEL_GUARDS_ONLY:-} ran=
want() { # script... — true when the filter is unset or names one of them
  [ -z "$only" ] && return 0
  local s; for s in "$@"; do case " $only " in *" $s "*) ran=1; return 0 ;; esac; done
  return 1
}
[ -n "$only" ] && echo "only: $only"

bash_call() { jq -cn --arg c "$1" '{tool_name:"Bash", tool_input:{command:$c}}'; }
write_call() { jq -cn --arg a "$1" --arg f "$2" --arg c "${3:-x}" \
  '{tool_name:"Write", tool_input:{file_path:$f, content:$c}} + (if $a == "" then {} else {agent_type:$a} end)'; }

check() { # expected (0, 2 or ask) script payload label [env assignment]
  local want=$1 script=$2 payload=$3 label=$4 out got
  want "$script" || return 0
  out=$(echo "$payload" | env ${5:+"$5"} "./$script" 2>/dev/null); got=$?
  if [ "$got" = 0 ] && [ "$(echo "$out" | jq -r '.hookSpecificOutput.permissionDecision? // empty' 2>/dev/null)" = ask ]; then
    got=ask
  fi
  if [ "$got" = "$want" ]; then echo "ok   $script  $label"
  else echo "FAIL $script  $label: want $want, got $got"; fail=1; fi
}

if want git-guard.sh bash-guard.sh tests-dir-guard.sh; then
check 2 git-guard.sh  "$(bash_call 'git add -A')"          'git add -A'
check 2 git-guard.sh  "$(bash_call 'git add --all')"       'git add --all'
check 2 git-guard.sh  "$(bash_call 'git add .')"           'git add .'
check 2 git-guard.sh  "$(bash_call 'git add ./')"          'git add ./'
check 0 git-guard.sh  "$(bash_call 'git commit -m x')"     'git commit'
check 0 git-guard.sh  "$(bash_call 'git commit --amend')"  'git commit --amend'
check 2 git-guard.sh  "$(bash_call 'git commit -am x')"    'git commit -am'
check 2 git-guard.sh  "$(bash_call 'git commit --all -m x')" 'git commit --all'
check ask git-guard.sh "$(bash_call 'git push')"           'git push'
check ask git-guard.sh "$(bash_call 'git commit -m x && git push')" 'git commit, then push'
check 0 git-guard.sh  "$(bash_call 'git add docs/x.md')"   'git add <path>'
check 0 git-guard.sh  "$(bash_call 'git status')"          'git status'
# Variants of blanket staging and commit -a.
check 2 git-guard.sh  "$(bash_call 'git add -Av')"         'git add -Av'
check 2 git-guard.sh  "$(bash_call 'git add -u')"          'git add -u'
check 2 git-guard.sh  "$(bash_call 'git add --update')"    'git add --update'
check 2 git-guard.sh  "$(bash_call 'git add ..')"          'git add ..'
check 2 git-guard.sh  "$(bash_call 'git add :/')"          'git add :/'
check 2 git-guard.sh  "$(bash_call 'git add -- .')"        'git add -- .'
check 2 git-guard.sh  "$(bash_call 'git add "."')"         'git add "."'
check 2 git-guard.sh  "$(bash_call "git add '.'")"         "git add '.'"
check 2 git-guard.sh  "$(bash_call 'git add .;')"          'git add .;'
check 2 git-guard.sh  "$(bash_call 'cd x && git add -A')"  'git add -A after &&'
check 2 git-guard.sh  "$(bash_call 'git -C x add .')"      'git -C x add .'
check 0 git-guard.sh  "$(bash_call 'git add ./docs/x.md')" 'git add ./<path>'
check 2 git-guard.sh  "$(bash_call 'git commit -qam x')"   'git commit -qam'
check 2 git-guard.sh  "$(bash_call 'git commit -vam x')"   'git commit -vam'
check 0 git-guard.sh  "$(bash_call 'git commit -mall')"    'git commit -m with an a in the message'
check 0 git-guard.sh  "$(bash_call 'git commit -m "see -a"')" 'git commit, -a inside the message'
check 0 git-guard.sh  "$(bash_call 'git commit -m x && git log --all')" 'git commit, then git log --all'
# A push after git's global options or a wrapper still asks; a mention of one doesn't.
check ask git-guard.sh "$(bash_call 'git -C ../repo push')" 'git -C <dir> push'
check ask git-guard.sh "$(bash_call 'git -c k=v push')"    'git -c k=v push'
check ask git-guard.sh "$(bash_call 'git --no-pager push')" 'git --no-pager push'
check ask git-guard.sh "$(bash_call 'GIT_SSH=x env git push')" 'git push after VAR= and env'
check 0 git-guard.sh  "$(bash_call 'echo "git push"')"     'git push inside quotes'
check 0 git-guard.sh  "$(bash_call "grep -n 'git push' f")" 'git push as a grep pattern'
check 0 git-guard.sh  "$(bash_call $'git commit -F - <<\'EOF\'\nthen git push\nEOF')" 'git push in a heredoc'
# A push behind a keyword, after a comment, or in a command substitution still asks.
check ask git-guard.sh "$(bash_call 'if true; then git push; fi')" 'git push after then'
check ask git-guard.sh "$(bash_call $'# it\'s done\ngit push')" 'git push after a comment with an apostrophe'
check ask git-guard.sh "$(bash_call 'out="$(git push origin main 2>&1)"')" 'git push in "$(...)"'
check ask git-guard.sh "$(bash_call 'echo "`git push`"')"  'git push in "`...`"'
check ask git-guard.sh "$(bash_call $'git commit -m "$(cat <<\'EOF\'\nfix: an odd " quote\nEOF\n)" && git push')" 'heredoc commit message, then git push'
check ask git-guard.sh "$(bash_call $'echo $\'it\\\'s\' && git push')" "git push after \$'...'"
# Accepted misses: the guard reads text, not a shell, so these get past it.
check 0 git-guard.sh  "$(bash_call "sh -c 'git push'")"    'accepted miss: push inside sh -c'
check 0 git-guard.sh  "$(bash_call 'G=git; $G add -A')"    'accepted miss: git in a variable'
check 2 git-guard.sh  "$(bash_call 'git commit -m x')"     'git commit, commits block' MINNEL_GIT_GUARD_COMMITS=block
check ask git-guard.sh "$(bash_call 'git commit -m x')"    'git commit, commits ask' MINNEL_GIT_GUARD_COMMITS=ask
check 0 git-guard.sh  "$(bash_call 'git push')"            'git push, pushes allow' MINNEL_GIT_GUARD_PUSHES=allow
check 2 git-guard.sh  "$(bash_call 'git push')"            'git push, pushes block' MINNEL_GIT_GUARD_PUSHES=block
check 2 git-guard.sh  "$(bash_call 'git push')"            'git push, unknown setting' MINNEL_GIT_GUARD_PUSHES=0
check 2 git-guard.sh  "$(bash_call 'git add -A')"          'git add -A, pushes allow' MINNEL_GIT_GUARD_PUSHES=allow
check 2 git-guard.sh  "$(bash_call 'git commit -m x && git push')" 'commit then push, commits block' MINNEL_GIT_GUARD_COMMITS=block
check 0 git-guard.sh  "$(bash_call 'git add -A')"          'git add -A, staging allow' MINNEL_GIT_GUARD_STAGING=allow
check ask git-guard.sh "$(bash_call 'git add -A')"         'git add -A, staging ask' MINNEL_GIT_GUARD_STAGING=ask
check 2 git-guard.sh  "$(bash_call 'git add -A')"          'git add -A, staging block' MINNEL_GIT_GUARD_STAGING=block
check 2 git-guard.sh  "$(bash_call 'git add -A')"          'git add -A, unknown setting' MINNEL_GIT_GUARD_STAGING=0
check ask git-guard.sh "$(bash_call 'git commit -am x')"   'git commit -am, staging ask' MINNEL_GIT_GUARD_STAGING=ask
check 0 git-guard.sh  "$(bash_call 'git commit -am x')"    'git commit -am, staging allow' MINNEL_GIT_GUARD_STAGING=allow
check ask git-guard.sh "$(bash_call 'git add -A && git push')" 'git add -A then push, staging allow' MINNEL_GIT_GUARD_STAGING=allow

check 0 bash-guard.sh "$(bash_call 'rm -rf /tmp/x')"       'rm -rf: the guard has no rm rule'
check 2 bash-guard.sh "$(bash_call 'git push --force')"    'git push --force'
check 0 bash-guard.sh "$(bash_call 'ls -la')"              'ls -la'
# git behind a command, a wrapper, a path or -exec.
check 2 bash-guard.sh "$(bash_call 'cd /tmp && git push -f')" 'git push -f after &&'
check 2 bash-guard.sh "$(bash_call 'sudo -u root git push -f')" 'sudo -u root git push -f'
check 2 bash-guard.sh "$(bash_call 'xargs -0 git push -f')" 'xargs -0 git push -f'
check 2 bash-guard.sh "$(bash_call 'timeout 5 git push -f')" 'timeout 5 git push -f'
check 2 bash-guard.sh "$(bash_call 'find . -name x -exec git push -f {} +')" 'find -exec git push -f'
check 2 bash-guard.sh "$(bash_call '/usr/bin/git push -f')" '/usr/bin/git push -f'
check 2 bash-guard.sh "$(bash_call '\git push -f')"        '\git push -f'
# Force pushes; --force-with-lease passes to the git guard, which asks.
check 2 bash-guard.sh "$(bash_call 'git push -f')"         'git push -f'
check 2 bash-guard.sh "$(bash_call 'git push origin +main')" 'git push +refspec'
check 2 bash-guard.sh "$(bash_call 'git -C x push --force')" 'git -C x push --force'
check 0 bash-guard.sh "$(bash_call 'git push --force-with-lease')" 'git push --force-with-lease'
# Skipping git hooks: --no-verify on any git command, and git commit -n.
check 2 bash-guard.sh "$(bash_call 'git commit --no-verify -m x')" 'git commit --no-verify'
check 2 bash-guard.sh "$(bash_call 'git commit --no-veri -m x')" 'git commit --no-veri'
check 2 bash-guard.sh "$(bash_call 'git commit -n -m x')"  'git commit -n'
check 2 bash-guard.sh "$(bash_call 'git commit -qn -m x')" 'git commit -qn'
check 2 bash-guard.sh "$(bash_call 'git push --no-verify')" 'git push --no-verify'
check 2 bash-guard.sh "$(bash_call 'git merge --no-verify b')" 'git merge --no-verify'
check 2 bash-guard.sh "$(bash_call 'git -C d commit --no-verify -m x')" 'git -C d commit --no-verify'
check 2 bash-guard.sh "$(bash_call 'git add x && git commit -n -m x')" 'git commit -n after &&'
check ask bash-guard.sh "$(bash_call 'git commit --no-verify -m x')" 'git commit --no-verify, ask' MINNEL_BASH_GUARD=ask
check 0 bash-guard.sh "$(bash_call 'git commit --no-verify -m x')" 'git commit --no-verify, allow' MINNEL_BASH_GUARD=allow
check 0 bash-guard.sh "$(bash_call 'git commit -m "skip --no-verify"')" '--no-verify in a quoted message'
check 0 bash-guard.sh "$(bash_call 'git commit -mn')"      'git commit -m with the message n'
check 0 bash-guard.sh "$(bash_call 'git commit -uno -m x')" 'git commit -uno'
check 0 bash-guard.sh "$(bash_call 'git commit -Fn')"      'git commit -F with the file n'
check 0 bash-guard.sh "$(bash_call 'git commit -Cn')"      'git commit -C with the commit n'
check 0 bash-guard.sh "$(bash_call 'git commit -cn')"      'git commit -c with the commit n'
check 0 bash-guard.sh "$(bash_call 'git commit -tn')"      'git commit -t with the template n'
check 0 bash-guard.sh "$(bash_call 'git commit -Sn')"      'git commit -S with the key n'
check 0 bash-guard.sh "$(bash_call 'git fetch --no-v')"    'git fetch --no-v, short for --no-verbose'
check 0 bash-guard.sh "$(bash_call 'git merge --no-verify-signatures b')" 'git merge --no-verify-signatures'
check 0 bash-guard.sh "$(bash_call 'git commit --no-verbose -m x')" 'git commit --no-verbose'
check 0 bash-guard.sh "$(bash_call 'git commit --no-edit')" 'git commit --no-edit'
check 0 bash-guard.sh "$(bash_call 'git push -n')"         'git push -n, a dry run'
check 0 bash-guard.sh "$(bash_call 'echo git commit --no-verify')" 'git commit --no-verify as an argument'
# Mentions aren't commands (the false positives seen on 2026-11-23).
check 0 bash-guard.sh "$(bash_call "grep -E '\\bgit push -f\\b' f")" 'git push -f as a grep pattern'
check 0 bash-guard.sh "$(bash_call 'echo git push -f')"    'git push -f as an argument'
check 0 bash-guard.sh "$(bash_call $'python3 - <<\'EOF\'\ns = "git push -f"\nEOF')" 'git push -f in a heredoc'
check 2 bash-guard.sh "$(bash_call $'cat <<EOF > f\nit\'s fine\nEOF\ngit push -f')" 'git push -f after a heredoc'
# git behind a keyword, after a comment, or in a command substitution still blocks.
check 2 bash-guard.sh "$(bash_call 'for r in a b; do git push -f "$r"; done')" 'git push -f after do'
check 2 bash-guard.sh "$(bash_call '! git push -f')"       'git push -f after !'
check 2 bash-guard.sh "$(bash_call $'# it\'s a cleanup\ngit push -f')" 'git push -f after a comment with an apostrophe'
check 2 bash-guard.sh "$(bash_call 'echo "$(git push -f)"')" 'git push -f in "$(...)"'
check 2 bash-guard.sh "$(bash_call 'echo "$( (cd a); git push -f )"')" 'git push -f after a nested ( ) in "$(...)"'
check 2 bash-guard.sh "$(bash_call 'x=$((1<<2)); git push -f')" 'git push -f after a shift in $((...))'
check 2 bash-guard.sh "$(bash_call $'echo $((1<<n))\ngit push -f')" 'git push -f after a shift by a variable'
check 2 bash-guard.sh "$(bash_call $'(( x <<= n ))\ngit push -f')" 'git push -f after <<='
check 2 bash-guard.sh "$(bash_call 'coproc git push -f')"  'git push -f after coproc'
check 2 bash-guard.sh "$(bash_call '/usr/bin/env git push -f')" 'git push -f behind /usr/bin/env'
check 0 bash-guard.sh "$(bash_call 'echo "$(( 1 + 2 ))"; echo ${#a}')" 'arithmetic and ${#...}'
# DROP TABLE sits inside an argument, so it matches anywhere, a mention included.
check 2 bash-guard.sh "$(bash_call 'psql -c "DROP TABLE x"')" 'DROP TABLE in psql -c'
check 2 bash-guard.sh "$(bash_call 'git commit -m "explain DROP TABLE"')" 'accepted false positive: DROP TABLE in a message'
# Accepted misses: the guard reads text, not a shell, so these get past it.
check 0 bash-guard.sh "$(bash_call "sh -c 'git push -f'")" 'accepted miss: git push inside sh -c'
check 0 bash-guard.sh "$(bash_call 'eval "git push -f"')"  'accepted miss: git push inside eval'
check 0 bash-guard.sh "$(bash_call $'bash <<EOF\ngit push -f\nEOF')" 'accepted miss: git push in a script fed as a heredoc'
check 0 bash-guard.sh "$(bash_call 'echo "$(case a in a) git push -f;; esac)"')" 'accepted miss: a case pattern inside "$(...)"'
check 0 bash-guard.sh "$(bash_call 'git push -f')"         'git push -f, bash guard allow' MINNEL_BASH_GUARD=allow
check ask bash-guard.sh "$(bash_call 'git push --force')"  'git push --force, bash guard ask' MINNEL_BASH_GUARD=ask
check 0 bash-guard.sh "$(bash_call 'ls -la')"              'ls -la, bash guard ask' MINNEL_BASH_GUARD=ask
check 2 bash-guard.sh "$(bash_call 'git push -f')"         'git push -f, bash guard block' MINNEL_BASH_GUARD=block
check 2 bash-guard.sh "$(bash_call 'git push -f')"         'git push -f, unknown setting' MINNEL_BASH_GUARD=0

# Without command-segments.awk beside them, the guards block rather than pass everything.
lone=$(scratch) && cp bash-guard.sh git-guard.sh "$lone"/
for g in bash-guard.sh git-guard.sh; do
  want "$g" || continue
  bash_call 'ls' | "$lone/$g" 2>/dev/null
  if [ $? = 2 ]; then echo "ok   $g  blocks without command-segments.awk"
  else echo "FAIL $g  blocks without command-segments.awk"; fail=1; fi
done
rm -r "$lone"

check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.py)"        'test-writer, src/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/tests/test_a.py)" 'test-writer, tests/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/pkg/__tests__/a.js)" 'test-writer, __tests__/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/test/a_test.go)"   'test-writer, test/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/spec/a_spec.rb)"   'test-writer, spec/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/specs/a.spec.ts)"  'test-writer, specs/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/Tests/a.py)"       'test-writer, Tests/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/AppTests/a.swift)"    'test-writer, AppTests/'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/App.Tests/a.cs)"      'test-writer, App.Tests/'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/TESTS/a.py)"          'test-writer, TESTS/ (the match is case-sensitive)'
# A test runner's default file names count in any folder.
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/pkg/a_test.go)"     'test-writer, *_test.go'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/test_a.py)"         'test-writer, test_*.py at the root'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a_test.py)"     'test-writer, *_test.py'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/conftest.py)"       'test-writer, conftest.py at the root'
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/conftest.py)"   'test-writer, conftest.py in src/'
for kind in test spec; do
  for ext in js jsx ts tsx mjs cjs mts cts; do
    check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "/proj/src/a.$kind.$ext")" "test-writer, *.$kind.$ext"
  done
done
# Near misses of those names.
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/contest.py)"    'test-writer, contest.py'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/latest.ts)"     'test-writer, latest.ts'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/latest.go)" 'test-writer, latest.go'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/aspec.ts)" 'test-writer, aspec.ts'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/pkg/a_test.go.txt)" 'test-writer, a_test.go.txt'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a_test.py.txt)" 'test-writer, a_test.py.txt'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.test.helper.ts)" 'test-writer, a.test.helper.ts'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.spec.helper.ts)" 'test-writer, a.spec.helper.ts'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/contest_a.py)" 'test-writer, contest_a.py'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/myconftest.py)" 'test-writer, myconftest.py'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/test_a.py.txt)" 'test-writer, test_a.py.txt'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/conftest.py.txt)" 'test-writer, conftest.py.txt'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.test.helper.tsx)" 'test-writer, a.test.helper.tsx'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.spec.helper.tsx)" 'test-writer, a.spec.helper.tsx'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.test.helper.mts)" 'test-writer, a.test.helper.mts'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.spec.helper.mts)" 'test-writer, a.spec.helper.mts'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.test.md)"     'test-writer, a.test.md'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.spec.md)" 'test-writer, a.spec.md'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a_test.rb)"     'test-writer, a_test.rb'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/test.py)"       'test-writer, test.py'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/conftest.txt)"  'test-writer, conftest.txt'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/contests/a.py)" 'test-writer, contests/'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/test_helpers/prod.py)" 'test-writer, a test name on a folder, not the file'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/AppTests)"      'test-writer, a file named AppTests'
# A test file's name never overrides where it is.
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /tmp/a_test.go)"          'test-writer, a test name outside project'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/tests/../a_test.go)" 'test-writer, a test name behind tests/..'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/../a_test.go)"  'test-writer, a test name behind src/..'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/tests/../src/a.py)"  'test-writer, tests/../src/'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/tests/..)"            'test-writer, trailing ..'
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /tmp/tests/a.py)"          'test-writer, outside project'
check 0 tests-dir-guard.sh "$(write_call '' /proj/src/a.py)"                             'main session, src/'
check 0 tests-dir-guard.sh "$(write_call minnel:code-reviewer /proj/src/a.py)"      'other agent, src/'
fi

# Worktrees: Claude Code runs the hook from the main checkout with CLAUDE_PROJECT_DIR set to it,
# and test-writer edits files in a worktree that may sit outside the main checkout.
wt_dir=$(scratch) && mkdir -p "$wt_dir/main/tests" "$wt_dir/other/tests"
git -C "$wt_dir/main" init -q && git -C "$wt_dir/main" -c user.name=t -c user.email=t@example.com \
  commit -q --allow-empty -m init && git -C "$wt_dir/other" init -q
git -C "$wt_dir/main" worktree add -q "$wt_dir/outside" 2>/dev/null
git -C "$wt_dir/main" worktree add -q "$wt_dir/main/.claude/worktrees/w" 2>/dev/null
mkdir -p "$wt_dir/outside/src" "$wt_dir/outside/tests"
in_main="CLAUDE_PROJECT_DIR=$wt_dir/main"
if want git-guard.sh bash-guard.sh tests-dir-guard.sh; then
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/outside/tests/a.py")" 'test-writer, tests/ in a worktree outside the main checkout' "$in_main"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/outside/new/tests/a.py")" 'test-writer, a new tests/ in a worktree' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/outside/src/a.py")" 'test-writer, src/ in a worktree outside the main checkout' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/outside/tests/../src/a.py")" 'test-writer, tests/../src/ in a worktree' "$in_main"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/.claude/worktrees/w/tests/a.py")" 'test-writer, tests/ in .claude/worktrees/' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/.claude/worktrees/w/src/a.py")" 'test-writer, src/ in .claude/worktrees/' "$in_main"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/tests/a.py")" 'test-writer, tests/ in the main checkout' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/other/tests/a.py")" 'test-writer, tests/ in another repository' "$in_main"
mkdir -p "$wt_dir/main/tests/deep" "$wt_dir/main/src" && ln -s ../tests/deep "$wt_dir/main/src/link"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/src/link/../x.py")" 'test-writer, .. through a symlink into tests/' "$in_main"
# A tests/ symlink that leaves the repository is not a test directory of this one.
mkdir -p "$wt_dir/plain" "$wt_dir/main/lib" "$wt_dir/main/vendor" "$wt_dir/nogit/tests" "$wt_dir/nogit/lib"
ln -s "$wt_dir/other" "$wt_dir/main/lib/tests" && ln -s "$wt_dir/plain" "$wt_dir/main/vendor/tests"
ln -s "$wt_dir/plain" "$wt_dir/nogit/lib/tests"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/lib/tests/a.py")" 'test-writer, a tests/ symlink to another repository' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/vendor/tests/a.py")" 'test-writer, a tests/ symlink to a folder outside the repository' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/nogit/lib/tests/a.py")" 'test-writer, a tests/ symlink out of a project without git' "CLAUDE_PROJECT_DIR=$wt_dir/nogit"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/nogit/tests/a.py")" 'test-writer, tests/ in a project without git' "CLAUDE_PROJECT_DIR=$wt_dir/nogit"
# The same places, by a test file's name.
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/outside/src/a_test.go")" 'test-writer, a test name in a worktree outside the main checkout' "$in_main"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/.claude/worktrees/w/src/a_test.go")" 'test-writer, a test name in .claude/worktrees/' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/other/a_test.go")" 'test-writer, a test name in another repository' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/lib/tests/a_test.go")" 'test-writer, a test name through a symlink to another repository' "$in_main"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/nogit/lib/tests/a_test.go")" 'test-writer, a test name through a symlink out of a project without git' "CLAUDE_PROJECT_DIR=$wt_dir/nogit"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/nogit/lib/a_test.go")" 'test-writer, a test name in a project without git' "CLAUDE_PROJECT_DIR=$wt_dir/nogit"
# A project in a subfolder of its repository, from the main checkout and in a worktree.
in_app="CLAUDE_PROJECT_DIR=$wt_dir/main/app"; mkdir -p "$wt_dir/main/app/src" "$wt_dir/outside/app/src"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/app/src/a_test.go")" "test-writer, a test name in a subfolder project" "$in_app"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/app/tests/a.py")" "test-writer, tests/ in a subfolder project" "$in_app"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/main/app/src/a.py")" "test-writer, src/ in a subfolder project" "$in_app"
check 0 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/outside/app/src/a_test.go")" "test-writer, a test name in a subfolder project's worktree" "$in_app"
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer "$wt_dir/outside/app/src/a.py")" "test-writer, src/ in a subfolder project's worktree" "$in_app"

# With POSIXLY_CORRECT set, macOS bash's echo expands the payload's \n and \t, the JSON stops
# parsing and a guard reading it with echo lets the call through. The guards read it with printf.
check 2 bash-guard.sh "$(bash_call $'cd x\ngit push -f')" 'git push -f on a second line, POSIXLY_CORRECT set' POSIXLY_CORRECT=1
check ask git-guard.sh "$(bash_call $'cd x\ngit push')"    'git push on a second line, POSIXLY_CORRECT set' POSIXLY_CORRECT=1
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer /proj/src/a.py $'a\nb')" 'test-writer, multi-line content, POSIXLY_CORRECT set' POSIXLY_CORRECT=1
check 2 tests-dir-guard.sh "$(write_call minnel:test-writer $'/proj/src/a\tb.py')" 'test-writer, a tab in the path, POSIXLY_CORRECT set' POSIXLY_CORRECT=1

fi

# config-audit.sh: a throwaway project and home, each naming paths that exist and paths that don't.
if want config-audit.sh; then
audit_dir=$(scratch) && mkdir -p "$audit_dir/proj/docs" "$audit_dir/proj/.claude/agent-memory/r" \
  "$audit_dir/proj/.claude/skills/x" "$audit_dir/home/.claude/rules"
touch "$audit_dir/proj/docs/here.md" "$audit_dir/proj/.claude/skills/x/SKILL.md" "$audit_dir/proj/docs/c.json"
printf '%s\n' 'Gone: `docs/gone.md`, @docs/imported.md, `docs/gone_node.py::test_x`' \
  'Here: [h](docs/here.md), `docs/here.md:12`, `./docs/`, `docs/here.md::Here::fn`' \
  'Not paths: `/release`, `plans/`, `src/**/*.py`, `<name>/x.md`, `${CLAUDE_PLUGIN_ROOT}/x.sh`, `https://example.com/a.md`, `git@example.com:o/r.git`' \
  '@docs/linestart.md' \
  > "$audit_dir/proj/CLAUDE.md"
printf '%s\n' 'Beside it: `../../../docs/here.md`; by its tail: `x/SKILL.md`, `./x/SKILL.md`; gone: `.claude/agents/old.md`, `docs/c.js`, `node_modules/@types/gone/index.d.ts`' \
  > "$audit_dir/proj/.claude/agent-memory/r/note.md"
printf '%s\n' 'Gone: `~/.claude/gone.sh`. Here: `~/.claude/rules/r.md`. Another project'"'"'s: `docs/other.md`' \
  > "$audit_dir/home/.claude/rules/r.md"
mkdir -p "$audit_dir/home/.claude/agent-memory/a"
printf '%s\n' 'Gone: `docs/dotclaude-gone.md`' > "$audit_dir/proj/.claude/CLAUDE.md"
printf '%s\n' 'Gone: `docs/gone-in-local-file.md`' > "$audit_dir/proj/CLAUDE.local.md"
printf '%s\n' 'Gone: `~/.claude/am-gone.md`' > "$audit_dir/home/.claude/agent-memory/a/n.md"
awk 'BEGIN { for (i = 0; i < 90; i++) print "A recurring finding, written out at length to pass five KB." }' \
  > "$audit_dir/proj/.claude/agent-memory/r/big-note.md"
big_text() { awk 'BEGIN { for (i = 0; i < 120; i++) print "Long enough, at 120 lines, to pass five KB.     " }'; }
big_text > "$audit_dir/home/.claude/rules/long-rule.md"
mkdir -p "$audit_dir/proj/.claude/rules/agent-memory" "$audit_dir/proj/.claude/agent-memory-local/r"
big_text > "$audit_dir/proj/.claude/rules/agent-memory/long.md"
printf 'one\ntwo\nthree' > "$audit_dir/proj/.claude/rules/no-final-newline.md"
big_text > "$audit_dir/proj/.claude/agent-memory-local/r/big-local.md"
big_text > "$audit_dir/home/.claude/agent-memory/a/big-user.md"
big_text > "$audit_dir/proj/.claude/agent-memory/r/MEMORY.md"
big_text > "$audit_dir/proj/.claude/agent-memory-local/r/MEMORY.md"
big_text > "$audit_dir/home/.claude/agent-memory/a/MEMORY.md"
awk 'BEGIN { for (i = 0; i < 5120; i++) printf "x" }' > "$audit_dir/proj/.claude/agent-memory/r/edge.md"
git -C "$audit_dir/proj" init -q && git -C "$audit_dir/proj" add .claude/skills/x/SKILL.md docs/c.json
mkdir -p "$audit_dir/shared" && printf '%s\n' 'Gone: `~/.claude/linked-gone.sh`' > "$audit_dir/shared/linked.md"
ln -s "$audit_dir/shared/linked.md" "$audit_dir/home/.claude/rules/linked.md"
audit_out=$(CLAUDE_PROJECT_DIR="$audit_dir/proj" HOME="$audit_dir/home" sh ./config-audit.sh 2>&1)
audit_rc=$?
audit() { # has|lacks text label
  case "$audit_out" in *"$2"*) found=has ;; *) found=lacks ;; esac
  if [ "$found" = "$1" ]; then echo "ok   config-audit.sh  $3"
  else echo "FAIL config-audit.sh  $3: output $found '$2'"; fail=1; fi
}
[ "$audit_rc" = 0 ] && echo "ok   config-audit.sh  exits 0" || { echo "FAIL config-audit.sh  exits 0: got $audit_rc"; fail=1; }
audit has   '     4  CLAUDE.md'                                'line count of CLAUDE.md'
audit has   '~/.claude/rules/r.md'                             'lists a user rule'
audit has   'CLAUDE.md:1: docs/gone.md'                        'a missing code-span path'
audit has   'CLAUDE.md:1: docs/imported.md'                    'a missing @import'
audit has   'CLAUDE.md:1: docs/gone_node.py'                   'a missing file named with a test node id'
audit lacks '::'                                               'drops a test node id'
audit has   'CLAUDE.md:4: docs/linestart.md'                   'a missing @import at the start of a line'
audit has   'note.md:1: docs/c.js'                             'a file whose name only begins a project file'
audit has   'linked.md:1: ~/.claude/linked-gone.sh'            'a symlinked user rule'
audit has   '.claude/CLAUDE.md:1: docs/dotclaude-gone.md'      'reads .claude/CLAUDE.md'
audit has   'CLAUDE.local.md:1: docs/gone-in-local-file.md'    'reads CLAUDE.local.md'
audit has   'n.md:1: ~/.claude/am-gone.md'                     'reads user agent memory'
audit has   'note.md:1: node_modules/@types/gone/index.d.ts'   'a missing path with an @ in it'
audit has   'note.md:1: .claude/agents/old.md'                 'a missing path in agent memory'
audit has   'r.md:1: ~/.claude/gone.sh'                        'a missing ~/ path in a user rule'
audit lacks 'here.md'                                          'present paths, a :line suffix and ../ included'
audit lacks 'x/SKILL.md'                                       'a path that ends a project file'
audit lacks ': ./x/SKILL.md'                                   'a ./ path that ends a project file'
audit lacks ': ./docs/'                                        'a present directory'
audit lacks '/release'                                         'skips a slash command'
audit lacks 'plans/'                                           'skips a bare directory name'
audit lacks '*.py'                                             'skips a glob'
audit lacks '<name>'                                           'skips a placeholder'
audit lacks 'CLAUDE_PLUGIN_ROOT'                               'skips a variable'
audit lacks 'example.com'                                      'skips a URL and a git remote'
audit lacks 'docs/other.md'                                    'skips a relative path in a user rule'
audit has   '     6 KB  .claude/agent-memory/r/big-note.md'     'flags a memory note over 5 KB'
audit lacks 'KB  .claude/agent-memory/r/note.md'              'leaves a small note unflagged'
audit lacks 'KB  ~/.claude/rules/long-rule.md'                'flags only memory, not rules'
audit lacks 'KB  .claude/rules/agent-memory/long.md'          'a rule under a folder named agent-memory'
audit has   'KB  .claude/agent-memory-local/r/big-local.md'   'flags a large local memory note'
audit has   'KB  ~/.claude/agent-memory/a/big-user.md'        'flags a large user memory note'
audit lacks 'KB  .claude/agent-memory/r/MEMORY.md'            'skips a memory index'
audit lacks 'KB  .claude/agent-memory-local/r/MEMORY.md'      'skips a local memory index'
audit lacks 'KB  ~/.claude/agent-memory/a/MEMORY.md'          'skips a user memory index'
audit lacks 'KB  .claude/agent-memory/r/edge.md'              'a note of exactly 5 KB is not over'
audit has   '     3  .claude/rules/no-final-newline.md'        'counts a last line with no newline'
audit lacks 'projects/'                                         'no argument: no auto-memory folder'
audit lacks 'Auto-memory'                                       'no argument: no auto-memory lines'

# config-audit.sh with an auto-memory folder: p is over 200 lines, q over 25,000 characters, e at
# both limits.
am="$audit_dir/home/.claude/projects"
mkdir -p "$am/p/memory/.git" "$am/q" "$am/e"
awk 'BEGIN { for (i = 0; i < 201; i++) print "- [n](n.md) — a line" }' > "$am/p/memory/MEMORY.md"
printf '%s\n' 'Gone: `docs/am-note-gone.md`, `~/.claude/am-home-gone.md`. Live: `docs/c.json`' \
  > "$am/p/memory/am-note.md"
big_text > "$am/p/memory/am-big.md"
printf '%s\n' 'Gone: `docs/in-dot-git.md`' > "$am/p/memory/.git/inside.md"
awk 'BEGIN { for (i = 0; i < 150; i++) printf "%0199d\n", 0 }' > "$am/q/MEMORY.md"
awk 'BEGIN { for (i = 0; i < 200; i++) printf "%0124d\n", 0 }' > "$am/e/MEMORY.md"
mem_run() { CLAUDE_PROJECT_DIR="$audit_dir/proj" HOME="$audit_dir/home" sh ./config-audit.sh "$1" 2>&1; }
mem() { # has|lacks output text label
  case "$2" in *"$3"*) found=has ;; *) found=lacks ;; esac
  if [ "$found" = "$1" ]; then echo "ok   config-audit.sh  $4"
  else echo "FAIL config-audit.sh  $4: output $found '$3'"; fail=1; fi
}
p_out=$(mem_run "$am/p/memory"); p_rc=$?
[ "$p_rc" = 0 ] && echo "ok   config-audit.sh  exits 0 with a folder" || { echo "FAIL config-audit.sh  exits 0 with a folder: got $p_rc"; fail=1; }
mem has   "$p_out" '~/.claude/projects/p/memory/am-note.md'         'lists an auto-memory note'
mem has   "$p_out" '     1  ~/.claude/projects/p/memory/am-note.md'  'counts an auto-memory note'"'"'s lines'
mem lacks "$p_out" 'inside.md'                                       'skips a .git/ in the folder'
mem has   "$p_out" 'am-note.md:1: docs/am-note-gone.md'              'a missing relative path in auto memory'
mem has   "$p_out" 'am-note.md:1: ~/.claude/am-home-gone.md'         'a missing ~/ path in auto memory'
mem lacks "$p_out" 'docs/c.json'                                     'a relative path that resolves in the project'
mem has   "$p_out" 'KB  ~/.claude/projects/p/memory/am-big.md'       'flags an auto-memory note over 5 KB'
mem has   "$p_out" '  ~/.claude/projects/p/memory/MEMORY.md  (201 lines,' 'flags an index over 200 lines'
mem has   "$p_out" '.claude/agents/old.md'                           'still audits the project with a folder'
q_out=$(mem_run "$am/q")
mem has   "$q_out" '  ~/.claude/projects/q/MEMORY.md  (150 lines, 29999 characters)' 'flags an index over 25,000 characters'
mem lacks "$q_out" 'KB  ~/.claude/projects/q/MEMORY.md'              'skips the auto-memory index in the 5 KB check'
mkdir -p "$am/u" && awk 'BEGIN { for (i = 1; i <= 201; i++) printf "%s%s", (i > 1 ? "\n" : ""), "- a line" }' > "$am/u/MEMORY.md"
mem has   "$(mem_run "$am/u")" '  ~/.claude/projects/u/MEMORY.md  (201 lines,' 'counts an index'"'"'s unterminated last line'
mkdir -p "$am/n" && printf '%s\n' 'Gone: `docs/n-gone.md`' > "$am/n/note.md"
n_out=$(mem_run "$am/n")
mem has   "$n_out" 'No auto-memory folder with a MEMORY.md, skipped: ~/.claude/projects/n' 'refuses a folder with no MEMORY.md'
mem lacks "$n_out" 'n-gone.md'                                       'reads nothing in a folder with no MEMORY.md'
ln -s "$am/p/memory" "$am/link"
mem has   "$(mem_run "$am/link")" '~/.claude/projects/link/am-note.md' 'follows a symlinked folder'
printf '%s\n' 'Gone: `docs/txt-gone.md`' > "$am/p/memory/x.txt"
txt_out=$(mem_run "$am/p/memory")
mem lacks "$txt_out" 'x.txt'                                         'lists only Markdown files'
mem has   "$(mem_run "$am/e")" 'Auto-memory index past what loads (200 lines or 25,000 characters):
  none'                                                                'an index at 200 lines and under 25,000 characters is not over'
mem has   "$(mem_run "$am/q/")" '  ~/.claude/projects/q/MEMORY.md  (150' 'a trailing slash on the folder'
mem has   "$(mem_run '~/.claude/projects/e')" '~/.claude/projects/e/MEMORY.md' 'a quoted ~/ folder'

# What Claude Code measures: characters as JavaScript counts them, after it drops frontmatter,
# each HTML comment that starts a block, and blank lines at either end. idx NAME writes stdin to
# that folder's MEMORY.md; over and whole run the audit on it. rows N [TEXT] prints N lines, list
# items unless TEXT says otherwise. zeros prints 124 lines of 200 characters: 24,924 with their
# newlines, so a last line of 76 makes 25,000.
idx() { mkdir -p "$am/$1" && cat > "$am/$1/MEMORY.md"; }
rows() { awk -v n="$1" -v s="${2:-- a line}" 'BEGIN { for (i = 1; i <= n; i++) print s }'; }
zeros() { awk 'BEGIN { for (i = 0; i < 124; i++) printf "%0200d\n", 0 }'; }
over()  { mem has "$(mem_run "$am/$1")" "  ~/.claude/projects/$1/MEMORY.md  ($2" "$3"; }
whole() { mem has "$(mem_run "$am/$1")" 'characters):
  none' "$2"; }
awk 'BEGIN { for (i = 0; i < 100; i++) { for (j = 0; j < 120; j++) printf "—"; print "" } }' | idx mb
whole mb 'counts characters, not bytes: 36,100 bytes of 12,100 characters'
awk 'BEGIN { for (i = 0; i < 125; i++) { for (j = 0; j < (i < 124 ? 200 : 77); j++) printf "—"; print "" } }' | idx mbover
over mbover '125 lines, 25001 characters)' 'counts a three-byte character once'
{ zeros; printf '%076d\n' 0; } | idx c25001
whole c25001 'a final newline is not counted: 25,001 characters with it'
{ zeros; printf '%077d\n' 0; } | idx c25002
over c25002 '125 lines, 25001 characters)' 'flags an index one character over'
{ zeros; printf '%075d\360\237\230\200\n' 0; } | idx emoji
over emoji '125 lines, 25001 characters)' 'counts an emoji as two characters'
{ printf '  \t  '; zeros; printf '%076d  \t  \n' 0; } | idx edge
whole edge 'spaces and tabs before the first line and after the last are not counted'
{ printf '%s\n' '' '  ' '	'; rows 200; printf '%s\n' '   ' '' '	'; } | idx ends
whole ends 'blank lines at either end are not counted'
{ printf '%s\n' '---'; printf 'description: \360\237\230\200\n---\n'; zeros; printf '%076d\n' 0; } | idx fmemoji
whole fmemoji 'an emoji in frontmatter is not counted'

{ printf '%s\n' '---' 'name: index' '---'; rows 200; } | idx fm
whole fm 'frontmatter is not counted: 203 lines, 200 after it'
{ printf '%s\n' '---' "description: $(awk 'BEGIN { printf "%0300d", 0 }')" '---'; zeros; } | idx fmchars
whole fmchars 'frontmatter is dropped before the characters are counted'
{ printf '%s\n' '--- 	' 'name: index' '---'; rows 200; } | idx fmsp
whole fmsp 'frontmatter may open with a space and a tab after its ---'
{ printf '%s\n' '---'; rows 201; printf '%s\n' '---'; } | idx fmlast
whole fmlast 'frontmatter may close on the last line'
{ printf '%s\n' '---' '---'; rows 200; } | idx fmempty
whole fmempty 'empty frontmatter is not counted'
{ printf '%s\n' '----'; rows 100; printf '%s\n' '---'; rows 100; } | idx fmfour
over fmfour '202 lines,' 'a first line of four dashes opens no frontmatter'
{ printf '%s\n' '---' 'name: a---b' 'more: 1' '---'; rows 198; } | idx fmmid
over fmmid '201 lines,' 'frontmatter ends at the first --- after its first line, even inside a line'
{ rows 50; printf '%s\n' '---' 'name: not frontmatter' 'a: 1' '---'; rows 150; } | idx rule
over rule '204 lines,' 'a --- pair below the first line is not frontmatter'
{ printf '%s\n' '---' 'name: never closed'; rows 199; } | idx fmopen
over fmopen '201 lines,' 'frontmatter that is never closed is counted'

{ rows 50; printf '%s\n' '<!--' 'note 1' 'note 2' '-->' '<!-- a note -->' '<!-- another -->'; rows 150; } | idx com
whole com 'comments that start a line are not counted: 206 lines, 200 after them'
{ rows 100; printf '%s\n' '<!-- note -->' '' '' ''; rows 100; } | idx comblank
whole comblank 'empty lines after a dropped comment are not counted'
{ rows 100; printf '%s\n' '<!-- note -->' '  '; rows 100; } | idx comspace
over comspace '201 lines,' 'a line of spaces after a dropped comment is counted'
{ printf '%s\n' '<!-- one --> <!-- two -->'; rows 200; } | idx comcom
whole comcom 'two comments on one line are not counted'
awk 'BEGIN { for (i = 0; i < 100; i++) printf "- a line <!-- %0250d -->\n", 0 }' | idx inline
over inline '100 lines, 26899 characters)' 'a comment inside a line is counted'
{ rows 100; printf '%s\n' '<!--'; rows 100; } | idx comopen
over comopen '201 lines,' 'a comment that is never closed is counted'
{ rows 198; printf '%s\n' '<!-- one --> kept' '<!-- two --> kept' '<!--' 'three' '--> kept'; } | idx tail
over tail '201 lines,' 'text after a comment stays as a line'
{ printf '%s\n' '<!-- closed -->'; rows 100; printf '%s\n' '<!--'; rows 100; } | idx comtwo
over comtwo '201 lines,' 'a closed comment before one that is never closed'
{ printf '%s\n' '<!-->'; rows 200; } | idx comodd
over comodd '201 lines,' 'a <!--> line is counted'
{ printf '%s\n' '<!-->'; rows 100; printf '%s\n' '- a line <!-- inline -->'; rows 99; } | idx comodd2
over comodd2 '201 lines,' 'a <!--> line does not run on to a later -->'
{ printf '%s\n' '<!--->'; rows 100; printf '%s\n' '- a line <!-- inline -->'; rows 99; } | idx comodd3
over comodd3 '201 lines,' 'a <!---> line does not run on to a later -->'
{ printf '%s\n' '<!--> text -->'; rows 200; } | idx comodd4
whole comodd4 'a <!--> line closed by a --> of its own is not counted'
{ printf '%s\n' '<!-- a --> <!-- b --> <!-- c -->'; rows 200; } | idx comthree
whole comthree 'three comments on one line are not counted'
{ printf '%s\n' '<!-- a --> keep <!-- b -->'; rows 200; } | idx comkeep
over comkeep '201 lines,' 'text between two comments stays as a line'
{ rows 200; printf '%s\n' '<!-- note -->'; } | idx comlast
whole comlast 'a comment on the last line is not counted'

{ rows 50; printf '%s\n' '```' '<!--' 'note 1' 'note 2' '-->' '```'; rows 146; } | idx fence
over fence '202 lines,' 'a comment in a code fence is counted'
{ rows 50; printf '%s\n' '```' 'code' '```' '<!-- note -->'; rows 147; } | idx fenceend
whole fenceend 'a comment after a fence closes is not counted'
{ rows 100; printf '%s\n' '```' 'code' '```' '  <!-- note -->'; rows 97; } | idx fenceitem
whole fenceitem 'a fence ends the list item'
{ printf '%s\n' 'plain text' '```' 'code' '```' '  <!-- note -->'; rows 196; } | idx fencetext
whole fencetext 'a fence ends the paragraph'
{ rows 50; printf '%s\n' '~~~' '<!--' 'note' '-->' '~~~'; rows 146; } | idx tilde
over tilde '201 lines,' 'a comment in a ~~~ fence is counted'
{ rows 50; printf '%s\n' '~~~' '```' '<!--' 'note' '-->' '~~~'; rows 145; } | idx tildetick
over tildetick '201 lines,' 'a ``` line does not close a ~~~ fence'
{ rows 100; printf '%s\n' 'text with ``` inside' '<!-- note -->'; rows 99; } | idx tickmid
whole tickmid 'a ``` inside a line opens no fence'

{ printf '%s\n' '  <!-- note -->'; rows 200; } | idx indtop
whole indtop 'an indented comment that starts the file is not counted'
{ rows 100; printf '%s\n' ' <!-- note -->'; rows 100; } | idx ind1
whole ind1 'a comment indented less than its list item'"'"'s text is not counted'
{ rows 100 '* a line'; printf '%s\n' ' <!-- note -->'; rows 100 '+ a line'; } | idx indstar
whole indstar 'a * marker starts a list item'
{ rows 100 '+ a line'; printf '%s\n' ' <!-- note -->'; rows 100; } | idx indplus
whole indplus 'a + marker starts a list item'
{ rows 198; printf '%s\n' '  <!-- one -->' '  <!-- two -->' '  <!-- three -->'; } | idx indent
over indent '201 lines,' 'a comment indented as far as its list item'"'"'s text is counted'
{ rows 100; printf '%s\n' '' '  <!-- note -->'; rows 100; } | idx indblank
over indblank '202 lines,' 'a blank line does not end the list item'
{ rows 100 '1. a line'; printf '%s\n' '  <!-- note -->'; rows 100 '1. a line'; } | idx indord2
whole indord2 'a numbered item'"'"'s text starts three columns in: two spaces is less'
{ rows 100 '1. a line'; printf '%s\n' '   <!-- note -->'; rows 100 '1. a line'; } | idx indord3
over indord3 '201 lines,' 'a numbered item'"'"'s text starts three columns in: three spaces is counted'
{ rows 100 '10. a line'; printf '%s\n' '   <!-- note -->'; rows 100 '10. a line'; } | idx indten
whole indten 'a two-digit item'"'"'s text starts four columns in: three spaces is less'
{ rows 100 '1) a line'; printf '%s\n' '  <!-- note -->'; rows 100 '1) a line'; } | idx indparen
whole indparen 'a 1) marker starts a numbered item'
{ rows 100; printf '%s\n' ' <!-- one -->' '  <!-- two -->'; rows 100; } | idx indtwo
whole indtwo 'a dropped comment ends the list item'
{ rows 100; printf '%s\n' '# Heading' '  <!-- note -->'; rows 99; } | idx indhead
whole indhead 'a heading ends the list item and is not paragraph text'
{ rows 100; printf '%s\n' 'plain text' '  <!-- note -->'; rows 99; } | idx indpara
over indpara '201 lines,' 'an indented comment after a line of text continues the paragraph'
{ printf '%s\n' '# Heading' '' '  <!-- note -->'; rows 198; } | idx indgap
whole indgap 'an indented comment after a blank line outside a list is not counted'
{ printf '%s\n' '# Heading' '' '  indented text' '  <!-- note -->'; rows 197; } | idx indtext
over indtext '201 lines,' 'an indented comment after indented text continues the paragraph'
{ printf '%s\n' '# Heading' '' '    <!-- note -->'; rows 198; } | idx ind4
over ind4 '201 lines,' 'a comment indented four spaces is counted'
{ printf '%s\n' '# Heading' '' 'a <!-- note -->'; rows 198; } | idx comcol
over comcol '201 lines,' 'a comment two characters into its line is counted'
{ printf '%s\n' 'plain text' '<!-- one -->' '  <!-- two -->'; rows 199; } | idx indafter
whole indafter 'a dropped comment ends the paragraph'
mem has   "$(mem_run "$am/none")" 'No auto-memory folder with a MEMORY.md, skipped: ~/.claude/projects/none' 'names a folder that is not there'
none_out=$(mem_run "$am/none"); none_rc=$?
mem lacks "$none_out" 'Auto-memory index'                            'no index check without a folder'
[ "$none_rc" = 0 ] && echo "ok   config-audit.sh  exits 0 with a missing folder" || { echo "FAIL config-audit.sh  exits 0 with a missing folder: got $none_rc"; fail=1; }
file_out=$(mem_run "$am/p/memory/am-note.md")
mem has   "$file_out" 'No auto-memory folder with a MEMORY.md, skipped:' 'a file is not a folder'
mem lacks "$file_out" '  ~/.claude/projects/p/memory/am-note.md'      'a file passed as the folder is not listed'
mem has   "$(mem_run '')" 'Paths that no longer exist:'               'an empty argument is no argument'
mem lacks "$(mem_run '')" 'Auto-memory'                               'an empty argument adds nothing'
empty_out=$(CLAUDE_PROJECT_DIR="$audit_dir/none" HOME="$audit_dir/none" sh ./config-audit.sh 2>&1); empty_rc=$?
case "$empty_rc:$empty_out" in
  0:*"  none"*) echo "ok   config-audit.sh  no files: exits 0 and reports none" ;;
  *) echo "FAIL config-audit.sh  no files: got $empty_rc"; fail=1 ;;
esac
rm -r "$audit_dir"
fi

# config-audit.sh in a repository whose file list is longer than a pipe holds, with SIGPIPE
# ignored as a CI runner leaves it: a reader that stopped at the first match would leave printf
# writing to a closed pipe. The rule names a folder and a file that only the list has, and both
# come first in it; a folder and a file it lacks; a folder that matches only if its "." is
# read as a pattern; and one that is the tail of a folder's name.
if want config-audit.sh; then
big_dir=$(scratch) && mkdir -p "$big_dir/proj/aa/deep/sub" "$big_dir/proj/zz" "$big_dir/home"
: > "$big_dir/proj/aa/deep/sub/first.md"
( cd "$big_dir/proj/zz" &&
  awk 'BEGIN { for (i = 1; i <= 4000; i++) print "a-file-with-a-name-long-enough-" i ".txt" }' |
    xargs touch )
printf '%s\n' 'By its path: `deep/sub/`. By its tail: `sub/first.md`.' \
  'Gone: `deep/gone.md`, `deep/nope/`, `deep/s.b/`, `eep/sub/`' \
  > "$big_dir/proj/CLAUDE.md"
git -C "$big_dir/proj" init -q
big_out=$(CLAUDE_PROJECT_DIR="$big_dir/proj" HOME="$big_dir/home" sh ./config-audit.sh 2>/dev/null)
big_err=$( (trap '' PIPE; CLAUDE_PROJECT_DIR="$big_dir/proj" HOME="$big_dir/home" sh ./config-audit.sh) 2>&1 >/dev/null )
[ -z "$big_err" ] && echo "ok   config-audit.sh  a long file list: nothing on standard error with SIGPIPE ignored" ||
  { echo "FAIL config-audit.sh  a long file list: nothing on standard error with SIGPIPE ignored: $big_err"; fail=1; }
big() { # has|lacks text label
  case "$big_out" in *"$2"*) found=has ;; *) found=lacks ;; esac
  if [ "$found" = "$1" ]; then echo "ok   config-audit.sh  a long file list: $3"
  else echo "FAIL config-audit.sh  a long file list: $3: output $found '$2'"; fail=1; fi
}
big has   'CLAUDE.md:2: deep/gone.md'  'a file the list lacks is reported'
big has   'CLAUDE.md:2: deep/nope/'    'a folder the list lacks is reported'
big has   'CLAUDE.md:2: deep/s.b/'     'a folder name is fixed text, not a pattern'
big has   'CLAUDE.md:2: eep/sub/'      'a folder name starts at a slash'
big lacks 'CLAUDE.md:1:'               'a folder and a file in the list are found'
if printf '%s\n' "$big_out" | grep -E '^[0-9]+$' >/dev/null; then
  echo "FAIL config-audit.sh  a long file list: prints no count of the matches"; fail=1
else echo "ok   config-audit.sh  a long file list: prints no count of the matches"; fi
rm -r "$big_dir"
fi

# config-audit.sh from a worktree: CLAUDE_PROJECT_DIR names the main checkout, and the
# worktree's own rules are the ones to read.
if want config-audit.sh; then
mkdir -p "$wt_dir/outside/.claude/rules"
printf '%s\n' 'Gone: `docs/worktree-gone.md`' > "$wt_dir/outside/.claude/rules/wt.md"
wt_audit=$(cd "$wt_dir/outside" && CLAUDE_PROJECT_DIR="$wt_dir/main" HOME="$wt_dir/none" sh "$OLDPWD/config-audit.sh" 2>&1)
case "$wt_audit" in
  *"wt.md:1: docs/worktree-gone.md"*) echo "ok   config-audit.sh  reads the worktree it runs in" ;;
  *) echo "FAIL config-audit.sh  reads the worktree it runs in"; fail=1 ;;
esac
fi
rm -rf "$wt_dir"

# A project in a subfolder of its repository: the three scripts that find their root take the
# nearest folder, from the one the session started in up, that holds one of Minnel's own files.
# app/ and app/deep/er/ hold docs/backlog.md, dod/ and paths/ one other marker each, and src/ none,
# so there the top is the project. Each folder's plan and rule name the folder.
if want plan-recovery.sh doctor.sh config-audit.sh; then
sb_dir=$(cd -P -- "$(scratch)" && pwd -P); r="$sb_dir/my repo"; scripts=$PWD
mkdir -p "$r/app/src/x" "$r/app/deep/er/y" "$r/src/z" "$sb_dir/unrel/docs/plans" "$sb_dir/bin" "$sb_dir/home"
for d in . app app/deep/er dod paths; do
  n=${d//\//-}; mkdir -p "$r/$d/docs/plans" "$r/$d/.claude/rules"
  printf '# P\n## Active plan\n- docs/plans/p.md\n' > "$r/$d/CLAUDE.md"
  printf '## Stage 1 — in %s [current]\n' "$n" > "$r/$d/docs/plans/p.md"
  printf 'Gone: `docs/gone-%s.md`\n' "$n" > "$r/$d/.claude/rules/here.md"
done
for d in . app app/deep/er; do printf '## Now\n- docs/plans/p.md\n' > "$r/$d/docs/backlog.md"; done
printf '# DoD\n' > "$r/dod/.claude/rules/definition-of-done.md"
printf '{}\n' > "$r/paths/.claude/minnel.json"
git -C "$r" init -q && git -C "$r" add app dod paths docs CLAUDE.md .claude &&
  git -C "$r" -c user.name=t -c user.email=t@example.com commit -q -m init &&
  git -C "$r" worktree add -q "$sb_dir/wt" 2>/dev/null
printf '## Stage 1 — in the worktree [current]\n' > "$sb_dir/wt/app/docs/plans/p.md"
printf 'Gone: `docs/gone-worktree.md`\n' > "$sb_dir/wt/app/.claude/rules/here.md"
git -C "$sb_dir/unrel" init -q; printf '## Now\n- docs/plans/u.md\n' > "$sb_dir/unrel/docs/backlog.md"
ln -s "$r/app" "$sb_dir/link"

if want plan-recovery.sh; then
sub() { # expected-output event project cwd label
  local out rc; out=$(jq -cn --arg e "$2" --arg c "$4" '{hook_event_name:$e, cwd:$c}' |
    CLAUDE_PROJECT_DIR="$3" ./plan-recovery.sh 2>&1); rc=$?
  if [ "$rc" = 0 ] && [ "$out" = "$1" ]; then echo "ok   plan-recovery.sh  subfolder: $5"
  else echo "FAIL plan-recovery.sh  subfolder: $5: want '$1', got rc $rc '$out'"; fail=1; fi
}
line() { # stage's folder, project folder to name|""
  local in=${2:+" in the repository's $2/ folder"}
  printf '%s' "Active plan$in: docs/plans/p.md, at Stage 1 — in $1 [current]. Read that stage of the plan before continuing its work, and run the accept skill before marking the stage done."; }
sub "$(line app '')" SessionStart "$r/app" "$r/app" 'the project is where the session started'
sub "$(line app '')" SessionStart "$sb_dir/link" "$sb_dir/link" 'the project named through a symlink'
sub "$(line app app)" SessionStart "$r/app/src/x" "$r/app/src/x" 'started below the project'
sub "$(line app-deep-er app/deep/er)" SessionStart "$r/app/deep/er/y" "$r/app/deep/er/y" 'the nearest of two projects'
sub "$(line app app)" SessionStart "$r/app/deep" "$r/app/deep" 'between two projects, the one above'
sub "$(line dod '')" SessionStart "$r/dod" "$r/dod" 'a Definition of Done marks the project'
sub "$(line . '')" SessionStart "$r/src/z" "$r/src/z" 'a plain folder uses the top'
sub "$(line . '')" SessionStart "$r" "$r/app" 'started at the top, a cd into a project changes nothing'
sub "$(line 'the worktree' app)" SessionStart "$r/app" "$sb_dir/wt" 'in a worktree, the same folder of the worktree'
sub "$(line 'the worktree' '')" SessionStart "$r/app" "$sb_dir/wt/app" 'in that folder of a worktree, it is not named'
sub "$(line app app)" SessionStart "$r/app" "$sb_dir/unrel" 'a cwd in another repository keeps the project'
sub "$(line app app)" SessionStart "$r/app" '' 'no cwd keeps the project'
sub "Keep in the summary that the active plan in the repository's app/ folder is docs/plans/p.md, at Stage 1 — in the worktree [current], and that its work continues from there." PreCompact "$r/app" "$sb_dir/wt" 'the compaction line names the folder'
printf '{"changelog":"docs/C.md"}\n' > "$r/paths/.claude/minnel.json"; printf '## Stage 1 [done]\n' > "$r/paths/docs/plans/p.md"
sub "Minnel paths for this project in the repository's paths/ folder (.claude/minnel.json): the changelog is docs/C.md. Where a Minnel skill gives a default path for one of these, use this path instead.
Active plan in the repository's paths/ folder: docs/plans/p.md, with every stage marked done. Read it before continuing its work." SessionStart "$r/paths" "$r" 'a paths file marks the project, and both lines name it'
rm "$r/paths/docs/plans/p.md"; printf '{}\n' > "$r/paths/.claude/minnel.json"
sub "The active-plan pointer in the repository's paths/ folder names docs/plans/p.md, which doesn't exist. Ask which plan is active before continuing planned work." SessionStart "$r/paths" "$r" 'the missing-plan line names the folder'
fi

if want config-audit.sh; then
# As the retro runs it: the start folder as an argument, and no CLAUDE_PROJECT_DIR.
audit() { # want lacks start-folder cwd label
  local out; out=$(unset CLAUDE_PROJECT_DIR; cd "$4" && HOME="$sb_dir/home" sh "$scripts/config-audit.sh" --start "$3" 2>&1)
  if [[ "$out" == *"here.md:1: docs/gone-$1.md"* && "$out" != *"docs/gone-$2.md"* ]]; then echo "ok   config-audit.sh  subfolder: $5"
  else echo "FAIL config-audit.sh  subfolder: $5: got '$out'"; fail=1; fi
}
audit app . "$r/app" "$r/app" 'the project is where the session started'
audit app . "$r/app/src/x" "$r/app/src/x" 'started below the project'
audit app-deep-er app "$r/app/deep/er/y" "$r/app/deep/er/y" 'the nearest of two projects'
audit dod . "$r/dod" "$r/dod" 'a Definition of Done marks the project'
audit paths . "$r/paths" "$r/paths" 'a paths file marks the project'
audit . app "$r/src/z" "$r/src/z" 'a plain folder uses the top'
audit worktree app "$r/app" "$sb_dir/wt" 'in a worktree, the same folder of the worktree'
audit app . "$r/app" "$sb_dir/unrel" 'a cwd in another repository keeps the project'
audit app . "$r/app" "$r" 'after a cd to the top, still the project'
audit app . '' "$r/app/src" 'an empty start folder falls back to the current one'
audit app . "$r/none" "$r/app" 'a start folder that is gone falls back to the current one'
bare=$(unset CLAUDE_PROJECT_DIR; cd "$r/app/src" && HOME="$sb_dir/home" sh "$scripts/config-audit.sh" 2>&1)
case "$bare" in *'docs/gone-app.md'*) echo "ok   config-audit.sh  subfolder: with no argument, the current folder" ;;
  *) echo "FAIL config-audit.sh  subfolder: with no argument, the current folder: got '$bare'"; fail=1 ;; esac
over=$(cd "$r" && CLAUDE_PROJECT_DIR="$r" HOME="$sb_dir/home" sh "$scripts/config-audit.sh" --start "$r/app" 2>&1)
case "$over" in *'docs/gone-app.md'*) echo "ok   config-audit.sh  subfolder: --start wins over CLAUDE_PROJECT_DIR" ;;
  *) echo "FAIL config-audit.sh  subfolder: --start wins over CLAUDE_PROJECT_DIR: got '$over'"; fail=1 ;; esac
# Shifting past the last argument ends dash, but not every sh.
lone=$(unset CLAUDE_PROJECT_DIR; cd "$r/app/src" && HOME="$sb_dir/home" sh "$scripts/config-audit.sh" --start 2>&1); lone_rc=$?
case "$lone_rc:$lone" in 0:*'docs/gone-app.md'*) echo "ok   config-audit.sh  subfolder: --start with nothing after it, the current folder" ;;
  *) echo "FAIL config-audit.sh  subfolder: --start with nothing after it, the current folder: got rc $lone_rc '$lone'"; fail=1 ;; esac
mkdir "$sb_dir/mem"; printf 'x\n' > "$sb_dir/mem/MEMORY.md"
mem=$(unset CLAUDE_PROJECT_DIR; cd "$r" && HOME="$sb_dir/home" sh "$scripts/config-audit.sh" --start "$r/app" "$sb_dir/mem" 2>&1)
case "$mem" in *"$sb_dir/mem/MEMORY.md"*'docs/gone-app.md'*) echo "ok   config-audit.sh  subfolder: the auto-memory folder after --start" ;;
  *) echo "FAIL config-audit.sh  subfolder: the auto-memory folder after --start: got '$mem'"; fail=1 ;; esac
# A path written from the repository's top is there; one in neither place is gone.
mkdir -p "$r/lib"; : > "$r/lib/a.js"; printf 'See `lib/a.js`, `lib/b.js`\n' > "$r/app/.claude/rules/paths.md"
for d in "$r/app" "$sb_dir/unrel"; do
  top=$(unset CLAUDE_PROJECT_DIR; cd "$d" && HOME="$sb_dir/home" sh "$scripts/config-audit.sh" --start "$r/app" 2>&1)
  case "$top" in *'paths.md:1: lib/a.js'*) echo "FAIL config-audit.sh  subfolder: a path from the repository's top is there, from ${d##*/}: got '$top'"; fail=1 ;;
    *'paths.md:1: lib/b.js'*) echo "ok   config-audit.sh  subfolder: a path from the repository's top is there, from ${d##*/}" ;;
    *) echo "FAIL config-audit.sh  subfolder: a missing path is still listed, from ${d##*/}: got '$top'"; fail=1 ;; esac
done
grep -qF 'config-audit.sh --start "${CLAUDE_PROJECT_DIR}"`' ../skills/retro/SKILL.md && echo "ok   config-audit.sh  the retro passes the start folder" ||
  { echo "FAIL config-audit.sh  the retro passes the start folder"; fail=1; }
fi

if want doctor.sh; then
printf '#!/bin/sh\ncase "$*" in "plugin list --json") pwd -P > "%s/cwd"; cat "%s/list.json" ;; *) echo "[]" ;; esac\n' "$sb_dir" "$sb_dir" > "$sb_dir/bin/claude"
chmod +x "$sb_dir/bin/claude"; printf '[]\n' > "$sb_dir/list.json"
# As the skill runs it: the start folder as an argument, and no CLAUDE_PROJECT_DIR.
subdoc() { # want|!unwanted start-folder|- cwd label
  local out rc; out=$(unset CLAUDE_PROJECT_DIR; cd "$3" && a=$2 && { [ "$a" = - ] && set -- || set -- "$a"; } &&
    HOME="$sb_dir/home" PATH="$sb_dir/bin:$PATH" MINNEL_LATEST_VERSION=0.12.0 sh "$scripts/doctor.sh" "$@" 2>&1); rc=$?
  case "$1" in
    !*) [[ "$rc" = 0 && "$out" == *"jq: on PATH"* && "$out" != *"${1#!}"* ]] ;;
    *)  [[ "$rc" = 0 && "$out" == *"$1"* ]] ;;
  esac && echo "ok   doctor.sh  subfolder: $4" || { echo "FAIL doctor.sh  subfolder: $4: got rc $rc '$out'"; fail=1; }
}
installed_at() { # scope version path
  jq -n --arg s "$1" --arg v "$2" --arg p "$3" '[{id:"minnel@minnel", scope:$s, version:$v, projectPath:$p}]' > "$sb_dir/list.json"; }
disabled() { # marks every entry in list.json as the CLI does where the plugin doesn't load
  jq 'map(.enabled = false)' "$sb_dir/list.json" > "$sb_dir/l" && mv "$sb_dir/l" "$sb_dir/list.json"
}
subdoc "OK    project folder: app/, in the repository at $r" "$r/app" "$r/app" 'names the project where the session started'
subdoc 'OK    project folder: app/,' "$r/app/src/x" "$r/app/src/x" 'names the project above the start folder'
subdoc 'OK    project folder: app/deep/er/,' "$r/app/deep/er/y" "$r/app/deep/er/y" 'names the nearest of two projects'
subdoc '!project folder' "$r" "$r" 'no project folder line at the top'
subdoc '!project folder' "$r/src/z" "$r/src/z" 'no project folder line in a plain folder'
subdoc "OK    project folder: app/, in the repository at $sb_dir/wt" "$r/app" "$sb_dir/wt" 'in a worktree, the same folder of the worktree'
subdoc "OK    project folder: app/, in the repository at $r" "$r/app" "$sb_dir/unrel" 'a cwd in another repository keeps the project'
subdoc 'OK    project folder: app/,' "$r/app" "$r" 'after a cd to the top, still the project'
subdoc 'OK    project folder: app/,' - "$r/app/src" 'with no argument, the current folder'
over=$(cd "$r" && HOME="$sb_dir/home" PATH="$sb_dir/bin:$PATH" MINNEL_LATEST_VERSION=0.12.0 CLAUDE_PROJECT_DIR="$r" sh "$scripts/doctor.sh" "$r/app" 2>&1)
case "$over" in *'OK    project folder: app/,'*) echo "ok   doctor.sh  subfolder: the argument wins over CLAUDE_PROJECT_DIR" ;;
  *) echo "FAIL doctor.sh  subfolder: the argument wins over CLAUDE_PROJECT_DIR: got '$over'"; fail=1 ;; esac
subdoc 'OK    project folder: app/,' '' "$r/app" 'an empty start folder falls back to the current one'
subdoc 'OK    project folder: app/,' "$r/none" "$r/app" 'a start folder that is gone falls back to the current one'
subdoc 'OK    Definition of Done: .claude/rules/definition-of-done.md' "$r/dod" "$r/dod" 'the Definition of Done in the project'
subdoc 'OK    paths file: .claude/minnel.json' "$r/paths" "$r/paths" 'the paths file in the project'
printf '/app/.claude/agent-memory/\n' > "$r/.gitignore"
subdoc 'WARN  agent memory' "$r/app" "$r/app" 'the project'"'"'s agent memory'
rm "$r/.gitignore"
# What loads from a folder above the project counts; what is beside it doesn't.
subdoc 'WARN  Definition of Done: not found' "$r/app" "$r/app" 'no Definition of Done in the project or above'
subdoc 'WARN  working agreement: not found' "$r/app" "$r/app" 'no working agreement in the project or above'
printf '## Definition of Done\n## Working agreement\n' >> "$r/CLAUDE.md"
subdoc 'OK    Definition of Done: a section in CLAUDE.md' "$r/app" "$r/app" 'a Definition of Done heading above the project'
subdoc 'OK    working agreement: a section in CLAUDE.md' "$r/app" "$r/app" 'a working agreement heading above the project'
mv "$r/CLAUDE.md" "$r/.claude/CLAUDE.md"
subdoc 'OK    working agreement: a section in CLAUDE.md' "$r/app" "$r/app" 'a heading in .claude/CLAUDE.md above the project'
printf -- '---\npaths: x\n---\n' > "$r/.claude/rules/working-agreement.md"
subdoc "WARN  working agreement: $r/.claude/rules/working-agreement.md has a paths: line" "$r/app" "$r/app" 'a paths: line in a working agreement above the project'
printf '# x\n' > "$r/.claude/rules/working-agreement.md"; cp "$r/.claude/rules/working-agreement.md" "$r/.claude/rules/definition-of-done.md"
subdoc "OK    Definition of Done: $r/.claude/rules/definition-of-done.md" "$r/app" "$r/app" 'a Definition of Done rule above the project'
subdoc "OK    working agreement: $r/.claude/rules/working-agreement.md" "$r/app" "$r/app" 'a working agreement rule above the project'
printf -- '---\npaths: x\n---\n' > "$r/app/.claude/rules/working-agreement.md"
subdoc 'WARN  working agreement: .claude/rules/working-agreement.md has a paths: line' "$r/app" "$r/app" 'the nearest working agreement is the one checked'
mkdir -p "$r/.claude/agents" "$r/dod/.claude/agents"; printf -- '---\nname: code-reviewer\n---\n' > "$r/dod/.claude/agents/cr.md"
subdoc 'OK    agent: no code-reviewer' "$r/app" "$r/app" 'an agent in a folder beside the project doesn'"'"'t load'
mv "$r/dod/.claude/agents/cr.md" "$r/.claude/agents/cr.md"
subdoc "WARN  agent: $r/.claude/agents/cr.md is a code-reviewer" "$r/app" "$r/app" 'an agent above the project'
mkdir -p "$r/app/src/.claude/agents"; mv "$r/.claude/agents/cr.md" "$r/app/src/.claude/agents/cr.md"
subdoc 'WARN  agent: src/.claude/agents/cr.md is a code-reviewer' "$r/app/src/x" "$r/app/src/x" 'an agent between the start folder and the project'
rm "$r/app/src/.claude/agents/cr.md"
# A project-scope install loads only in sessions started in its folder, a local-scope one anywhere
# in the checkout. Where one doesn't load, the CLI lists it with enabled false.
installed_at project 0.10.0 "$r/app"
subdoc "0.10.0, but the latest release is 0.12.0. Run: claude plugin update minnel@minnel --scope project in $r/app" "$r/app" "$r/app" 'a project-scope install in the start folder'
subdoc "--scope project in $r/app" "$r/app" "$r/app/src" 'a project-scope install in the start folder, after a cd below it'
disabled
subdoc 'SKIP  install checks: no user-scope entry' "$r/app/src/x" "$r/app/src/x" 'a project-scope install above the start folder doesn'"'"'t load'
installed_at project 0.10.0 "$r/app"
subdoc "The entry for $r/app is listed first, so it sets the version for the whole repository. Run: claude plugin update minnel@minnel --scope project in $r/app" "$r/app" "$sb_dir/wt" 'in a worktree, the main checkout'"'"'s install in the same folder'
installed_at project 0.10.0 "$r"; disabled
subdoc 'SKIP  install checks: no user-scope entry' "$r/app" "$r/app" 'a project-scope install at the top doesn'"'"'t load'
installed_at project 0.10.0 "$r"
subdoc "--scope project in $r" "$r" "$r/src" 'a project-scope install at the top, after a cd below it'
installed_at project 0.9.0 "$sb_dir/wt/app"
subdoc "0.9.0, but the latest release is 0.12.0. Run: claude plugin update minnel@minnel --scope project in $sb_dir/wt/app" "$r/app" "$sb_dir/wt" 'a worktree'"'"'s own entry, alone in the list, decides'
installed_at local 0.10.0 "$r"
subdoc "--scope local in $r" "$r/app" "$r/app" 'a local-scope install at the top'
installed_at local 0.10.0 "$r/app"
subdoc "--scope local in $r/app" "$r/src/z" "$r/src/z" 'a local-scope install in another folder of the checkout'
git -C "$r" worktree add -q "$r/.wt/w" 2>/dev/null; installed_at local 0.10.0 "$r/.wt/w"
subdoc "--scope local in $r/.wt/w" "$r/app" "$r/app" 'a local-scope install in a worktree below the checkout sets its version'
mkdir "$sb_dir/plain"; installed_at local 0.10.0 "$sb_dir/plain"
subdoc "--scope local in $sb_dir/plain" "$sb_dir/plain" "$sb_dir/plain" 'a local-scope install in a project that isn'"'"'t a repository'
mkdir "$sb_dir/plain2"
subdoc 'SKIP  install checks: no user-scope entry' "$sb_dir/plain2" "$sb_dir/plain2" 'another folder'"'"'s local-scope install, both outside git'
# One entry sets the version for the whole repository, whatever its scope: the first one listed
# that is user-scope or whose folder is in it (for a folder that is gone, its nearest existing
# parent). These helpers judge WARN and OK lines whole.
line_check() { # want|!unwanted label line — a missing line fails both
  case "$1" in
    !*) [[ -n "$3" && "$3" != *"${1#!}"* ]] ;;
    *)  [[ "$3" == *"$1"* ]] ;;
  esac && echo "ok   doctor.sh  $2" || { echo "FAIL doctor.sh  $2: got '$3'"; fail=1; }
}
current() { printf '%s' "OK    minnel@minnel at $1 scope: 0.12.0, the latest release"; } # scope
stale() { # scope [version]
  printf '%s' "WARN  minnel@minnel at $1 scope: ${2:-0.10.0}, but the latest release is 0.12.0."; }
update() { printf '%s' "Run: claude plugin update minnel@minnel --scope $1 in $2"; } # scope folder
plain() { printf '%s' "$(stale "$1") $(update "$1" "$2")"; } # scope folder — ours decides
in_first() { # scope deciding-path folder-to-run-in [version] — not the start folder's entry
  printf '%s' "$(stale "$1" "${4:-}") *The entry for $2 is listed first, so it sets the version for the whole repository.*$(update "$1" "$3")"
}
idle() { # scope version deciding-path [deciding-scope, if another] — the start folder's own entry, when another decides
  printf '%s' "OK    minnel@minnel at $1 scope for this folder: $2. This entry decides nothing: the ${4:-$1}-scope one for $3 is listed first."
}
under_user() { # scope version — the start folder's own entry, when the user-scope one decides
  printf '%s' "OK    minnel@minnel at $1 scope for this folder: $2. This entry decides nothing: the user-scope one is listed first."
}
gone() { printf '%s' "a $1-scope entry for minnel@minnel names $2, which no longer exists."; } # scope path
behind=$(stale project)
update_advice() { # label our-folder line — the whole line, unchanged
  if [ "$3" = "$behind $(update project "$2")" ]; then echo "ok   doctor.sh  $1"
  else echo "FAIL doctor.sh  $1: got '$3'"; fail=1; fi
}
listed() { # (scope version path)... — list.json: entries in that order; a user-scope path is ''
  jq -n '$ARGS.positional as $p | [range(0; $p | length; 3) as $i |
    {id:"minnel@minnel", scope:$p[$i], version:$p[$i+1]} +
    if $p[$i] == "user" then {} else {projectPath:$p[$i+2]} end]' --args "$@" > "$sb_dir/list.json"
}
report() { # start-folder cwd — the whole report, as subdoc runs the doctor
  (unset CLAUDE_PROJECT_DIR; cd "$2" && HOME="$sb_dir/home" PATH="$sb_dir/bin:$PATH" MINNEL_LATEST_VERSION=0.12.0 \
    sh "$scripts/doctor.sh" "$1" 2>&1)
}
install_lines() { # label report pattern... — one install line for each pattern, no more, and no reinstall
  local label=$1 out=$2 got pat l hit good=1; shift 2
  got=$(grep ' at [a-z]* scope' <<<"$out")
  [[ "$(grep -c . <<<"$got")" = "$#" && "$out" != *'claude plugin uninstall'* ]] || good=
  for pat in "$@"; do
    hit=; while IFS= read -r l; do [[ "$l" == $pat ]] && hit=1; done <<<"$got"
    [ -n "$hit" ] || good=
  done
  [ -n "$good" ] && echo "ok   doctor.sh  $label" || { echo "FAIL doctor.sh  $label: got '$got'"; fail=1; }
}
listed project 0.9.0 "$r/src" project 0.10.0 "$r/app"
install_lines 'subfolder: another folder of the repository listed first' "$(report "$r/app" "$r/app")" \
  "$(in_first project "$r/src" "$r/src" 0.9.0)" "$(idle project 0.10.0 "$r/src")"
listed project 0.9.0 "$sb_dir/wt/app" project 0.10.0 "$r/app"
install_lines 'subfolder: the worktree'"'"'s same folder listed first' "$(report "$r/app" "$r/app")" \
  "$(in_first project "$sb_dir/wt/app" "$sb_dir/wt/app" 0.9.0)" "$(idle project 0.10.0 "$sb_dir/wt/app")"
listed local 0.10.0 "$sb_dir/wt" local 0.12.0 "$r/app"
out=$(report "$r/app" "$r/app")
install_lines 'local: a stale worktree entry listed first is warned about, ours decides nothing' "$out" \
  "$(in_first local "$sb_dir/wt" "$sb_dir/wt")" "$(idle local 0.12.0 "$sb_dir/wt")"
line_check 'the installs above are at 0.10.0. In' 'local: the running copy is compared with the deciding entry alone' "$out"
listed local 0.12.0 "$sb_dir/wt" local 0.10.0 "$r/app"
out=$(report "$r/app" "$r/app")
install_lines 'local: a current worktree entry listed first, ours stale: no warning' "$out" \
  "$(current local)" "$(idle local 0.10.0 "$sb_dir/wt")"
line_check 'the installs above are at 0.12.0. In' 'local: the running copy ignores our entry when it decides nothing' "$out"
listed local 0.12.0 "$r/app" local 0.10.0 "$sb_dir/wt"
out=$(report "$r/app" "$r/app")
install_lines 'local: ours listed first, a stale worktree entry after it: one line' "$out" "$(current local)"
line_check "!$sb_dir/wt" 'local: an entry that decides nothing is not mentioned' "$out"
line_check 'the installs above are at 0.12.0. In' 'local: the running copy ignores a later entry' "$out"
listed local 0.10.0 "$r/app" local 0.12.0 "$sb_dir/wt/app"
install_lines 'local: from a worktree, the main checkout'"'"'s entry listed first' "$(report "$r/app" "$sb_dir/wt")" \
  "$(in_first local "$r/app" "$r/app")" "$(idle local 0.12.0 "$r/app")"
listed local 0.10.0 "$r/app/src" local 0.12.0 "$r/app"
install_lines 'local: a subfolder'"'"'s entry listed first' "$(report "$r/app" "$r/app")" \
  "$(in_first local "$r/app/src" "$r/app/src")" "$(idle local 0.12.0 "$r/app/src")"
listed local 0.10.0 "$r/.wt/gone" local 0.12.0 "$r/app"
out=$(report "$r/app" "$r/app")
install_lines 'local: a deleted folder in the repository listed first decides, updated from the start folder' "$out" \
  "$(in_first local "$r/.wt/gone" "$r/app")" "$(idle local 0.12.0 "$r/.wt/gone")"
line_check "!$(gone local "$r/.wt/gone")" 'local: a deciding entry that is gone is not also said to decide nothing' "$out"
listed local 0.9.0 "$sb_dir/gone-wt" local 0.10.0 "$r/app"
out=$(report "$r/app" "$r/app")
install_lines 'local: a deleted worktree outside the repository listed first, ours decides' "$out" "$(plain local "$r/app")"
line_check "$(gone local "$sb_dir/gone-wt")" 'local: a gone entry that decides nothing is said to' "$out"
listed local 0.9.0 "$sb_dir/unrel" local 0.10.0 "$r/app"
install_lines 'local: another repository'"'"'s entry listed first, ours decides' "$(report "$r/app" "$r/app")" "$(plain local "$r/app")"
listed local 0.10.0 "$sb_dir/wt" user 0.12.0 ''
install_lines 'local: a leftover worktree entry beside a current user-scope one still decides' "$(report "$r/app" "$r/app")" \
  "$(in_first local "$sb_dir/wt" "$sb_dir/wt")" "$(current user)"
listed local 0.10.0 "$r/app"
install_lines 'local: the update advice for ours alone is unchanged' "$(report "$r/app" "$r/app")" "$(plain local "$r/app")"
listed local 0.9.0 gone-wt local 0.10.0 "$r/app"
install_lines 'local: a missing folder with no parent in its path is not in the repository' "$(report "$r/app" "$r/app")" "$(plain local "$r/app")"
listed local 0.10.0 ''
install_lines 'local: an entry that names no folder decides nothing' "$(report "$r/app" "$r/app")"
listed local 0.9.0 "$sb_dir/wt" local 0.10.0 "$r/app"
jq '.[0].id = "minnel@other"' "$sb_dir/list.json" > "$sb_dir/l" && mv "$sb_dir/l" "$sb_dir/list.json"
install_lines 'local: each marketplace has its own deciding entry' "$(report "$r/app" "$r/app")" \
  "WARN  minnel@other at local scope: 0.9.0, *Run: claude plugin update minnel@other --scope local in $sb_dir/wt" "$(plain local "$r/app")"
listed local 0.12.0 "$sb_dir/wt/app" project 0.9.0 "$sb_dir/wt/app"
install_lines 'a folder'"'"'s second entry, at another scope, decides nothing' "$(report "$r/app" "$sb_dir/wt")" \
  "$(current local)" "$(idle project 0.9.0 "$sb_dir/wt/app" local)"
# Project scope follows the same rule.
listed project 0.10.0 "$sb_dir/wt" project 0.12.0 "$r/app"
out=$(report "$r/app" "$r/app")
install_lines 'project: a stale worktree entry listed first decides' "$out" \
  "$(in_first project "$sb_dir/wt" "$sb_dir/wt")" "$(idle project 0.12.0 "$sb_dir/wt")"
line_check 'the installs above are at 0.10.0. In' 'project: the running copy is compared with the deciding entry alone' "$out"
listed project 0.10.0 "$r/app/src" project 0.12.0 "$r/app"
install_lines 'project: a subfolder'"'"'s entry listed first decides' "$(report "$r/app" "$r/app")" \
  "$(in_first project "$r/app/src" "$r/app/src")" "$(idle project 0.12.0 "$r/app/src")"
listed project 0.10.0 "$r/.wt/gone" project 0.12.0 "$r/app"
out=$(report "$r/app" "$r/app")
install_lines 'project: a deleted folder in the repository listed first decides' "$out" \
  "$(in_first project "$r/.wt/gone" "$r/app")" "$(idle project 0.12.0 "$r/.wt/gone")"
line_check "!$(gone project "$r/.wt/gone")" 'project: a deciding entry that is gone is not also said to decide nothing' "$out"
listed project 0.9.0 "$sb_dir/gone-wt" project 0.10.0 "$r/app"
out=$(report "$r/app" "$r/app")
install_lines 'project: a deleted worktree outside the repository listed first, ours decides' "$out" "$(plain project "$r/app")"
line_check "$(gone project "$sb_dir/gone-wt")" 'project: a gone entry that decides nothing is said to' "$out"
line_check "back up ~/.claude/plugins/installed_plugins.json and delete the entry by hand, since the CLI can't." 'a gone entry that decides nothing: how to tidy it away' "$out"
listed user 0.12.0 '' local 0.10.0 "$sb_dir/plain"
install_lines 'outside git, a user-scope entry listed first decides' "$(report "$sb_dir/plain" "$sb_dir/plain")" \
  "$(current user)" "$(under_user local 0.10.0)"
listed project 0.10.0 "$sb_dir/wt" local 0.12.0 "$r/app"
install_lines 'a project-scope entry listed before a current local one decides' "$(report "$r/app" "$r/app")" \
  "$(in_first project "$sb_dir/wt" "$sb_dir/wt")" "$(idle local 0.12.0 "$sb_dir/wt" project)"
listed local 0.10.0 "$sb_dir/wt" project 0.12.0 "$r/app"
install_lines 'a local-scope entry listed before a current project one decides' "$(report "$r/app" "$r/app")" \
  "$(in_first local "$sb_dir/wt" "$sb_dir/wt")" "$(idle project 0.12.0 "$sb_dir/wt" local)"
for scope in project local; do
  listed user 0.12.0 '' "$scope" 0.10.0 "$r/app"
  out=$(report "$r/app" "$r/app")
  install_lines "$scope: a current user-scope entry listed first decides, ours stale: no warning" "$out" \
    "$(current user)" "$(under_user "$scope" 0.10.0)"
  line_check 'the installs above are at 0.12.0. In' "$scope: the running copy ignores our entry under a user-scope one" "$out"
done
listed project 0.10.0 "$sb_dir/wt" user 0.12.0 ''
install_lines 'project: a stale entry listed before a current user-scope one decides' "$(report "$r/app" "$r/app")" \
  "$(in_first project "$sb_dir/wt" "$sb_dir/wt")" "$(current user)"
# Where the plugin doesn't load, only the user-scope line and the gone entries that decide nothing
# are left.
listed project 0.10.0 "$r/.wt/gone" project 0.10.0 "$r/src" local 0.10.0 "$r/app" project 0.9.0 "$sb_dir/gone-wt" user 0.12.0 ''
disabled
out=$(report "$r/app" "$r/app")
install_lines 'enabled false: only the user-scope line' "$out" "$(current user)"
line_check "!$(gone project "$r/.wt/gone")" 'enabled false: a gone entry that would decide is not reported' "$out"
line_check "$(gone project "$sb_dir/gone-wt")" 'enabled false: a gone entry that decides nothing is still reported' "$out"
# git is asked about the entries once for each plugin id, not once for each entry of it: 12 other
# repositories' entries ahead of ours take about 30 calls, and took over 160.
real_git=$(command -v git); mkdir "$sb_dir/gitbin"
printf '#!/bin/sh\necho x >> "%s/git-calls"\nexec "%s" "$@"\n' "$sb_dir" "$real_git" > "$sb_dir/gitbin/git"; chmod +x "$sb_dir/gitbin/git"
others=(); for i in 1 2 3 4 5 6 7 8 9 10 11 12; do others+=(project 0.12.0 "$sb_dir/unrel"); done
listed "${others[@]}" project 0.10.0 "$r/app"
out=$(PATH="$sb_dir/gitbin:$PATH"; (unset CLAUDE_PROJECT_DIR; cd "$r/app" && HOME="$sb_dir/home" PATH="$sb_dir/bin:$PATH" \
  MINNEL_LATEST_VERSION=0.12.0 sh "$scripts/doctor.sh" "$r/app" 2>&1))
install_lines 'ours listed after many other repositories'"'"' decides' "$out" "$(plain project "$r/app")"
calls=$(grep -c x "$sb_dir/git-calls")
[ "$calls" -gt 12 ] && [ "$calls" -lt 60 ] && echo "ok   doctor.sh  many entries: git is asked once for each" ||
  { echo "FAIL doctor.sh  many entries: git is asked once for each: $calls calls"; fail=1; }
# The CLI's enabled answer is for the folder it runs in.
asked_from() { # label start-folder cwd folder-expected
  local got want; rm -f "$sb_dir/cwd"; report "$2" "$3" >/dev/null
  got=$(cat "$sb_dir/cwd" 2>/dev/null); want=$(cd -P -- "$4" && pwd -P)
  [ "$got" = "$want" ] && echo "ok   doctor.sh  $1" || { echo "FAIL doctor.sh  $1: want '$want', got '$got'"; fail=1; }
}
asked_from 'the install list is read from the start folder, not an unrelated cwd' "$r/app" "$sb_dir/unrel" "$r/app"
asked_from 'the install list is read from the start folder of a worktree' "$r/app" "$sb_dir/wt" "$sb_dir/wt/app"
grep -qF 'doctor.sh "${CLAUDE_PROJECT_DIR}"`' "$scripts/../skills/doctor/SKILL.md" && echo "ok   doctor.sh  the skill passes the start folder" ||
  { echo "FAIL doctor.sh  the skill passes the start folder"; fail=1; }
fi
rm -rf "$sb_dir"
fi

# plan-recovery.sh: SessionStart names the active plan and its stage; PreCompact asks the summary
# to keep them. Each case runs against a throwaway project.
if want plan-recovery.sh; then
pr_dir=$(scratch)
recover() { # expected-substring|"" event project label [env assignment]
  local want=$1 event=$2 proj=$3 label=$4 out
  out=$(jq -cn --arg e "$event" --arg c "$proj" '{hook_event_name:$e, cwd:$c}' |
    env ${5:+"$5"} CLAUDE_PROJECT_DIR="$proj" ./plan-recovery.sh 2>&1); local rc=$?
  if [ "$rc" = 0 ] && { { [ -z "$want" ] && [ -z "$out" ]; } || { [ -n "$want" ] && [[ "$out" == *"$want"* ]]; }; }; then
    echo "ok   plan-recovery.sh  $label"
  else echo "FAIL plan-recovery.sh  $label: want '${want:-no output}', got rc $rc '$out'"; fail=1; fi
}
new_proj() { mkdir -p "$pr_dir/$1/docs/plans/archive" && printf '%s\n' "$pr_dir/$1"; }
plan_file() { # path stage-markers...
  local f=$1; shift; printf '# Plan: x\n' > "$f"
  local n=1; for m in "$@"; do printf '\n## Stage %s — step %s   [%s]\n- [ ] x\n' "$n" "$n" "$m" >> "$f"; n=$((n+1)); done
}

p=$(new_proj none); recover '' SessionStart "$p" 'no backlog, no CLAUDE.md: silent'
p=$(new_proj idle); printf '## Now (this plan)\n- (none — no active plan)\n\n## Next\n- see docs/plans/other.md\n' > "$p/docs/backlog.md"
plan_file "$p/docs/plans/other.md" current
recover '' SessionStart "$p" 'Now names no plan: silent, even with a plan path further down'
p=$(new_proj live); printf '## Now (this plan)\n- Release: x — plan: docs/plans/r.md\n' > "$p/docs/backlog.md"
plan_file "$p/docs/plans/r.md" done current 'not started'
recover 'Active plan: docs/plans/r.md, at Stage 2 — step 2 [current].' SessionStart "$p" 'names the plan and its [current] stage'
recover 'run the accept skill before marking the stage done.' SessionStart "$p" 'asks for the accept skill before the stage is marked done'
recover 'Keep in the summary that the active plan is docs/plans/r.md, at Stage 2' PreCompact "$p" 'PreCompact asks the summary to keep them'
recover '' SessionStart "$p" 'off switch' MINNEL_PLAN_RECOVERY=off
plan_file "$p/docs/plans/r.md" 'not started' current
recover 'at Stage 2 — step 2 [current].' SessionStart "$p" '[current] wins over an earlier stage not started'
printf '# Plan\n\n## Stage 1 — fix \\c and \\n handling   [current]\n' > "$p/docs/plans/r.md"
recover 'handling [current]. Read that stage' SessionStart "$p" 'a backslash in the stage heading prints as written'
p=$(new_proj nomark); printf '## Now\n- [r](plans/r.md)\n' > "$p/docs/backlog.md"
plan_file "$p/docs/plans/r.md" done 'not started'
recover 'Active plan: docs/plans/r.md, at Stage 2 — step 2 [not started].' SessionStart "$p" 'a link beside the backlog; first stage not done'
p=$(new_proj dated); printf '## Now\n- docs/plans/r.md\n' > "$p/docs/backlog.md"
plan_file "$p/docs/plans/r.md" 'done 2026-12-15' 'not started'
recover 'at Stage 2 — step 2 [not started].' SessionStart "$p" 'a dated [done YYYY-MM-DD] marker counts as done'
p=$(new_proj notdone); printf '## Now\n- docs/plans/r.md\n' > "$p/docs/backlog.md"
plan_file "$p/docs/plans/r.md" 'done-ish' 'not started'
recover 'at Stage 1 — step 1 [done-ish].' SessionStart "$p" '[done-ish] is not done'
plan_file "$p/docs/plans/r.md" 'done 2026-12-15 extra' 'not started'
recover 'at Stage 1 — step 1 [done 2026-12-15 extra].' SessionStart "$p" 'text after the date is not a done marker'
plan_file "$p/docs/plans/r.md" 'done -' 'not started'
recover 'at Stage 1 — step 1 [done -].' SessionStart "$p" 'a done marker needs a digit to start its date'
p=$(new_proj dateddone); printf '## Now\n- docs/plans/r.md\n' > "$p/docs/backlog.md"; plan_file "$p/docs/plans/r.md" 'done 2026-12-15' 'done 2026-12-16'
recover 'with every stage marked done' SessionStart "$p" 'every stage done, dated'
p=$(new_proj alldone); printf '## Now\n- docs/plans/r.md\n' > "$p/docs/backlog.md"; plan_file "$p/docs/plans/r.md" done done
recover 'with every stage marked done' SessionStart "$p" 'every stage done'
p=$(new_proj nostage); printf '## Now\n- docs/plans/r.md\n' > "$p/docs/backlog.md"; printf '# Plan\n' > "$p/docs/plans/r.md"
recover 'Active plan: docs/plans/r.md. Read it' SessionStart "$p" 'a plan with no stages'
p=$(new_proj archived); printf '## Now\n- done: docs/plans/archive/r.md\n' > "$p/docs/backlog.md"; plan_file "$p/docs/plans/archive/r.md" current
recover '' SessionStart "$p" 'an archived plan does not count'
p=$(new_proj missing); printf '## Now\n- docs/plans/gone.md\n' > "$p/docs/backlog.md"
recover "names docs/plans/gone.md, which doesn't exist" SessionStart "$p" 'a pointer to a missing plan'
recover '' PreCompact "$p" 'a pointer to a missing plan, PreCompact: silent'
p=$(new_proj claudemd); printf '# Project\n\nExample: docs/plans/example.md\n\n## Active plan\ndocs/plans/r.md\n' > "$p/CLAUDE.md"
plan_file "$p/docs/plans/r.md" current
recover 'Active plan: docs/plans/r.md, at Stage 1' SessionStart "$p" "CLAUDE.md's Active plan section, without a backlog"
printf '# Backlog\n\n## Next\n- x\n' > "$p/docs/backlog.md"
recover 'Active plan: docs/plans/r.md, at Stage 1' SessionStart "$p" "CLAUDE.md's section, when the backlog has no Now"
p=$(new_proj readme); printf '## Active plan\nSee docs/plans/README.md\n' > "$p/CLAUDE.md"
recover '' SessionStart "$p" 'a pointer to docs/plans/README.md is not a plan'
printf '## Active plan\nSee docs/plans/README.md, which names docs/plans/r.md\n' > "$p/CLAUDE.md"; plan_file "$p/docs/plans/r.md" current
recover 'Active plan: docs/plans/r.md' SessionStart "$p" 'a plan named after the README on the same line'
p=$(new_proj custom); printf 'Live: docs/plans/r.md\n' > "$p/docs/plans/README.md"; plan_file "$p/docs/plans/r.md" current
recover 'Active plan: docs/plans/r.md, at Stage 1' SessionStart "$p" 'MINNEL_PLAN_POINTER, a file with no heading' MINNEL_PLAN_POINTER=docs/plans/README.md
# .claude/minnel.json, the paths file. exact compares the whole output, so a line too many fails.
exact() { # expected-output event project label [env assignment]
  local want=$1 event=$2 proj=$3 label=$4 out rc
  out=$(jq -cn --arg e "$event" --arg c "$proj" '{hook_event_name:$e, cwd:$c}' |
    env ${5:+"$5"} CLAUDE_PROJECT_DIR="$proj" ./plan-recovery.sh 2>&1); rc=$?
  if [ "$rc" = 0 ] && [ "$out" = "$want" ]; then echo "ok   plan-recovery.sh  $label"
  else echo "FAIL plan-recovery.sh  $label: want '$want', got rc $rc '$out'"; fail=1; fi
}
paths_file() { mkdir -p "$1/.claude" && printf '%s\n' "$2" > "$1/.claude/minnel.json"; } # project json
paths_line() { printf '%s' "Minnel paths for this project (.claude/minnel.json): $1. Where a Minnel skill gives a default path for one of these, use this path instead."; }
at_stage() { printf '%s' "Active plan: $1, at Stage $2 — step $2 [current]. Read that stage of the plan before continuing its work, and run the accept skill before marking the stage done."; }
nl=$'\n'
p=$(new_proj paths); mkdir -p "$p/work/my plans/archive"
paths_file "$p" '{"definitionOfDone":"docs/dod.md","backlog":"work/BACKLOG.md","plans":"work/my plans","planPointer":"work/live.md","changelog":"docs/CHANGES.md"}'
printf 'Live: work/my plans/r.md\n' > "$p/work/live.md"; plan_file "$p/work/my plans/r.md" current
all=$(paths_line 'the Definition of Done is docs/dod.md; the backlog is work/BACKLOG.md; plans are in work/my plans/; the active-plan pointer is in work/live.md; the changelog is docs/CHANGES.md')
exact "$all$nl$(at_stage 'work/my plans/r.md' 1)" SessionStart "$p" 'paths file: every key, with planPointer and a plans folder with a space'
exact 'Keep in the summary that the active plan is work/my plans/r.md, at Stage 1 — step 1 [current], and that its work continues from there.' PreCompact "$p" 'paths file: no paths line before a compaction'
exact "$all" SessionStart "$p" 'paths file: the off switch leaves the paths line' MINNEL_PLAN_RECOVERY=off
printf '## Now\n- work/my plans/b.md\n' > "$p/work/BACKLOG.md"; plan_file "$p/work/my plans/b.md" done current
exact "$all$nl$(at_stage 'work/my plans/r.md' 1)" SessionStart "$p" 'paths file: planPointer wins over the backlog'
exact "$all$nl$(at_stage 'work/my plans/b.md' 2)" SessionStart "$p" 'paths file: MINNEL_PLAN_POINTER wins over planPointer' MINNEL_PLAN_POINTER=work/BACKLOG.md
paths_file "$p" '{"backlog":"work/BACKLOG.md","plans":"./work/my plans/"}'
some=$(paths_line 'the backlog is work/BACKLOG.md; plans are in work/my plans/')
exact "$some$nl$(at_stage 'work/my plans/b.md' 2)" SessionStart "$p" 'paths file: backlog, and a plans folder written with ./ and a closing /'
for v in 'work//my plans' 'work/./my plans' './/work/my plans//'; do
  paths_file "$p" "{\"backlog\":\"work/BACKLOG.md\",\"plans\":\"$v\"}"
  exact "$some$nl$(at_stage 'work/my plans/b.md' 2)" SessionStart "$p" "paths file: plans written '$v'"
done
now() { printf '## Now\n- %s\n' "$1" > "$p/work/BACKLOG.md"; }
now '[b](my plans/b.md)'; exact "$some$nl$(at_stage 'work/my plans/b.md' 2)" SessionStart "$p" 'paths file: a plan path relative to the backlog'
now '[b](b.md)'; exact "$some" SessionStart "$p" 'paths file: a bare file name is no plan'
now '[b](../work/my plans/b.md)'; exact "$some$nl$(at_stage 'work/my plans/b.md' 2)" SessionStart "$p" 'paths file: a plan path that climbs with ../'
now '[b](../my plans/b.md)'; exact "$some" SessionStart "$p" 'paths file: ../ from the backlog to another folder of the same name is no plan'
now 'old/work/my plans/b.md'; exact "$some" SessionStart "$p" 'paths file: a longer path that ends like the plans folder is no plan'
now 'work/my plans/archive/b.md'; exact "$some" SessionStart "$p" 'paths file: an archived plan does not count'
now 'work/my plans/README.md, then work/my plans/b.md'; exact "$some$nl$(at_stage 'work/my plans/b.md' 2)" SessionStart "$p" 'paths file: a plan named after the README on the same line'
now 'docs/plans/b.md'; plan_file "$p/docs/plans/b.md" current
exact "$some" SessionStart "$p" 'paths file: the default folder does not count beside a plans key'
p=$(new_proj dots); mkdir -p "$p/w.k/plans"; paths_file "$p" '{"plans":"w.k/plans"}'
printf '## Now\n- wok/plans/r.md\n' > "$p/docs/backlog.md"; plan_file "$p/w.k/plans/r.md" current
exact "$(paths_line 'plans are in w.k/plans/')" SessionStart "$p" 'paths file: a dot in the plans folder is a dot, not any character'
# Unusable values and files: the defaults apply, and the hook says nothing.
p=$(new_proj badpaths); printf '## Now\n- docs/plans/r.md\n' > "$p/docs/backlog.md"; plan_file "$p/docs/plans/r.md" current
printf '## Now\n- docs/plans/x.md\n' > "$pr_dir/outside.md"
for bad in "\"$pr_dir/outside.md\"" '"../outside.md"' '"docs/../../outside.md"' '"docs/$(id).md"' '"docs/a\nb.md"' '"."' '"./"' '""' '" docs/b.md"' '"docs/b.md "' '"docs/b.md /"' '7' 'null' '["docs/x.md"]'; do
  paths_file "$p" "{\"backlog\":$bad}"
  exact "$(at_stage docs/plans/r.md 1)" SessionStart "$p" "paths file: backlog $(printf '%s' "$bad" | sed "s|$pr_dir|/abs|") is ignored"
done
for bad in '{"backlog":' '["work/BACKLOG.md"]' '{"backlog":"a.md"} {"backlog":"b.md"}' '{}' ''; do
  paths_file "$p" "$bad"
  exact "$(at_stage docs/plans/r.md 1)" SessionStart "$p" "paths file: $(printf '%s' "${bad:-an empty file}") changes nothing"
done
# A worktree: the hook takes the plan from the cwd's checkout, not CLAUDE_PROJECT_DIR's.
p=$(new_proj repo); printf '## Now\n- docs/plans/r.md\n' > "$p/docs/backlog.md"; plan_file "$p/docs/plans/r.md" current 'not started'
git -C "$p" init -q && git -C "$p" add docs && git -C "$p" -c user.name=t -c user.email=t@example.com commit -q -m init
git -C "$p" worktree add -q "$pr_dir/wt" 2>/dev/null && plan_file "$pr_dir/wt/docs/plans/r.md" done current
out=$(jq -cn --arg c "$pr_dir/wt" '{hook_event_name:"SessionStart", cwd:$c}' | CLAUDE_PROJECT_DIR="$p" ./plan-recovery.sh)
[[ "$out" == *"Stage 2"* ]] && echo "ok   plan-recovery.sh  reads the plan in the cwd's worktree" ||
  { echo "FAIL plan-recovery.sh  reads the plan in the cwd's worktree: got '$out'"; fail=1; }
mkdir "$pr_dir/wt/work"; printf '## Now\n- docs/plans/r.md\n' > "$pr_dir/wt/work/b.md"; paths_file "$pr_dir/wt" '{"backlog":"work/b.md"}'
out=$(jq -cn --arg c "$pr_dir/wt" '{hook_event_name:"SessionStart", cwd:$c}' | CLAUDE_PROJECT_DIR="$p" ./plan-recovery.sh)
[[ "$out" == *"the backlog is work/b.md."*"Stage 2"* ]] && echo "ok   plan-recovery.sh  paths file: read from the cwd's worktree" ||
  { echo "FAIL plan-recovery.sh  paths file: read from the cwd's worktree: got '$out'"; fail=1; }
# A cwd in another repository (Claude ran cd there) doesn't switch the project's plan.
o=$(new_proj otherrepo); printf '## Now\n- docs/plans/o.md\n' > "$o/docs/backlog.md"; plan_file "$o/docs/plans/o.md" current
git -C "$o" init -q
out=$(jq -cn --arg c "$o" '{hook_event_name:"SessionStart", cwd:$c}' | CLAUDE_PROJECT_DIR="$p" ./plan-recovery.sh)
[[ "$out" == *"docs/plans/r.md"* ]] && echo "ok   plan-recovery.sh  a cwd in another repository keeps the project's plan" ||
  { echo "FAIL plan-recovery.sh  a cwd in another repository keeps the project's plan: got '$out'"; fail=1; }
paths_file "$o" '{"backlog":"other.md"}'
out=$(jq -cn --arg c "$o" '{hook_event_name:"SessionStart", cwd:$c}' | CLAUDE_PROJECT_DIR="$p" ./plan-recovery.sh)
[[ "$out" == *"docs/plans/r.md"* && "$out" != *"other.md"* ]] && echo "ok   plan-recovery.sh  paths file: another repository's is not read" ||
  { echo "FAIL plan-recovery.sh  paths file: another repository's is not read: got '$out'"; fail=1; }
n=$(new_proj norepo); printf '## Now\n- docs/plans/n.md\n' > "$n/docs/backlog.md"; plan_file "$n/docs/plans/n.md" current
out=$(jq -cn --arg c "$o" '{hook_event_name:"SessionStart", cwd:$c}' | CLAUDE_PROJECT_DIR="$n" ./plan-recovery.sh)
[[ "$out" == *"docs/plans/n.md"* ]] && echo "ok   plan-recovery.sh  a project outside git keeps its plan when cwd is in a repository" ||
  { echo "FAIL plan-recovery.sh  a project outside git keeps its plan when cwd is in a repository: got '$out'"; fail=1; }
paths_file "$n" '{"backlog":"docs/b.md"}'; printf '## Now\n- docs/plans/n.md\n' > "$n/docs/b.md"; rm "$n/docs/backlog.md"
out=$(jq -cn --arg c "$o" '{hook_event_name:"SessionStart", cwd:$c}' | CLAUDE_PROJECT_DIR="$n" ./plan-recovery.sh)
[[ "$out" == *"the backlog is docs/b.md."*"docs/plans/n.md"* ]] && echo "ok   plan-recovery.sh  paths file: read in a project outside git" ||
  { echo "FAIL plan-recovery.sh  paths file: read in a project outside git: got '$out'"; fail=1; }
rm -rf "$pr_dir"
fi

# doctor.sh: each check against a throwaway project and home, with a stub claude on PATH that
# prints the install list and marketplace list from files.
if want doctor.sh; then
dr_dir=$(scratch); scripts=$PWD
mkdir -p "$dr_dir/bin" "$dr_dir/home/.claude/agents" "$dr_dir/other" "$dr_dir/proj"
printf '#!/bin/sh\ncase "$*" in\n  "plugin list --json") cat "$DR/list.json" ;;\n  "plugin marketplace list --json") cat "$DR/mkt.json" ;;\nesac\n' > "$dr_dir/bin/claude"
chmod +x "$dr_dir/bin/claude"
printf '[{"name":"minnel","source":"git","url":"https://example.com/m.git"}]\n' > "$dr_dir/mkt.json"
entries() { # writes list.json: one argument per entry, "scope version [path]"
  local out='[' sep='' s v p
  for e in "$@"; do read -r s v p <<<"$e"
    out="$out$sep{\"id\":\"minnel@minnel\",\"scope\":\"$s\",\"version\":\"$v\"${p:+,\"projectPath\":\"$p\"}}"; sep=,; done
  printf '%s]\n' "$out" > "$dr_dir/list.json"
}
doctor() { # want|!unwanted label [env assignment...] — runs in $dr_cwd, else $dr_dir/proj
  local want=$1 label=$2 out rc; shift 2
  out=$(cd "${dr_cwd:-$dr_dir/proj}" && env DR="$dr_dir" HOME="$dr_dir/home" PATH="$dr_dir/bin:$PATH" \
    CLAUDE_PROJECT_DIR="$dr_dir/proj" MINNEL_LATEST_VERSION=0.12.0 "$@" sh "$scripts/doctor.sh" 2>&1); rc=$?
  case "$want" in
    !*) [[ "$rc" = 0 && "$out" != *"${want#!}"* ]] ;;
    *)  [[ "$rc" = 0 && "$out" == *"$want"* ]] ;;
  esac && echo "ok   doctor.sh  $label" || { echo "FAIL doctor.sh  $label: got rc $rc '$out'"; fail=1; }
}
git -C "$dr_dir/proj" init -q
entries "user 0.9.0"
doctor 'WARN  minnel@minnel at user scope: 0.9.0, but the latest release is 0.12.0. Run: claude plugin update minnel@minnel --scope user' 'an older user-scope install, compared as numbers'
entries "user 0.12.0"
doctor 'OK    minnel@minnel at user scope: 0.12.0, the latest release' 'a user-scope install at the latest release'
doctor 'OK    minnel@minnel at user scope: 0.12.0, the latest release' 'a newer install than 0.9.1, compared as numbers' MINNEL_LATEST_VERSION=0.9.1
entries "project 0.10.0 $dr_dir/proj"
doctor "--scope project in $dr_dir/proj" 'an older project-scope install for this project'
entries "user 0.12.0" "project 0.9.0 $dr_dir/other"
doctor '!/other' 'a live entry for another project is not reported'
entries "user 0.12.0" "project 0.9.0 $dr_dir/gone"
doctor "OK    a project-scope entry for minnel@minnel names $dr_dir/gone, which no longer exists. It decides nothing" 'a project-scope entry whose folder is gone, reported as deciding nothing'
entries "project 0.12.0 $dr_dir/other"
doctor 'SKIP  install checks: no user-scope entry and none for this project' 'no entry for this project'
entries "user 0.12.0"
doctor 'latest release not checked' 'a marketplace that is not on GitHub' MINNEL_LATEST_VERSION=
# The running copy: the copy doctor.sh belongs to, compared with the installs that decide what
# loads. CLAUDE_PLUGIN_ROOT points at a throwaway copy whose version each case sets.
copy_at() { mkdir -p "$dr_dir/copy/.claude-plugin"
  printf '{\n  "name": "minnel",\n  "version": "%s"\n}\n' "$1" > "$dr_dir/copy/.claude-plugin/plugin.json"; }
CP="CLAUDE_PLUGIN_ROOT=$dr_dir/copy"
copy_at 0.12.0
doctor 'OK    running copy: minnel 0.12.0, an installed version' 'a running copy at the installed version' "$CP"
entries "user 0.12.0" "project 0.12.0 $dr_dir/proj"
copy_at 0.11.0
doctor "WARN  running copy: minnel 0.11.0, from $dr_dir/copy, but the installs above are at 0.12.0. In the desktop app a copy synced from your claude.ai account runs in place of local installs" 'a running copy behind the installs, each version named once' "$CP"
entries "project 0.10.0 $dr_dir/proj" "user 0.12.0"
doctor 'but the installs above are at 0.10.0, 0.12.0. In' 'a running copy behind two installs at different versions' "$CP"
copy_at 0.10.0
doctor 'OK    running copy: minnel 0.10.0, an installed version' 'a running copy at one of two installed versions' "$CP"
entries "user 0.12.0" "project 0.10.0 $dr_dir/other"
doctor 'WARN  running copy: minnel 0.10.0' 'another project'"'"'s entry is not an install that loads here' "$CP"
entries "project 0.12.0 $dr_dir/other"
doctor "OK    running copy: minnel 0.10.0, from $dr_dir/copy" 'a running copy with no install for this project' "$CP"
doctor "OK    running copy: minnel 0.10.0, from $dr_dir/copy" 'an installed variable in the environment is ignored' "$CP" installed=0.9.0
# The CLI lists a copy synced from the claude.ai account with scope "synced"; it is not an install.
printf '[{"id":"minnel@synced","scope":"synced","version":"0.11.0","enabled":false},{"id":"minnel@minnel","scope":"user","version":"0.12.0"}]\n' > "$dr_dir/list.json"
copy_at 0.11.0
doctor 'WARN  running copy: minnel 0.11.0' 'a synced entry is not an install' "$CP"
doctor '!synced-scope entry' 'a synced entry is not reported as an install entry' "$CP"
rm "$dr_dir/copy/.claude-plugin/plugin.json"
doctor "SKIP  running copy: no version in $dr_dir/copy/.claude-plugin/plugin.json" 'a running copy with no version' "$CP"
entries "user 0.12.0"
doctor 'OK    agent: no code-reviewer' 'no other code-reviewer agent'
mkdir -p "$dr_dir/proj/.claude/agents" && printf -- '---\nname: code-reviewer\n---\nx\n' > "$dr_dir/proj/.claude/agents/cr.md"
doctor 'WARN  agent: .claude/agents/cr.md is a code-reviewer beside minnel:code-reviewer' 'a project code-reviewer agent'
mv "$dr_dir/proj/.claude/agents/cr.md" "$dr_dir/home/.claude/agents/cr.md"
doctor 'WARN  agent: ~/.claude/agents/cr.md is a code-reviewer' 'a user code-reviewer agent'
rm "$dr_dir/home/.claude/agents/cr.md"
doctor 'WARN  Definition of Done: not found' 'no Definition of Done'
# The root: a worktree of the project reads the worktree's files; cwd in an unrelated repository
# keeps the project's.
git -C "$dr_dir/proj" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m init
git -C "$dr_dir/proj" worktree add -q "$dr_dir/wt" 2>/dev/null
mkdir -p "$dr_dir/wt/.claude/rules" "$dr_dir/unrel/.claude/rules" && git -C "$dr_dir/unrel" init -q
printf '# DoD\n' > "$dr_dir/wt/.claude/rules/definition-of-done.md"
printf '# DoD\n' > "$dr_dir/unrel/.claude/rules/definition-of-done.md"
dr_cwd=$dr_dir/wt doctor 'OK    Definition of Done: .claude/rules/definition-of-done.md' 'in a worktree, reads the worktree it runs in'
dr_cwd=$dr_dir/unrel doctor 'WARN  Definition of Done: not found' 'cwd in an unrelated repository keeps the project as root'
# In a worktree the main checkout's entry decides when it is listed first, and the worktree's own
# entry is reported as deciding nothing.
entries "project 0.10.0 $dr_dir/proj"
dr_cwd=$dr_dir/wt doctor "0.10.0, but the latest release is 0.12.0. The entry for $dr_dir/proj is listed first, so it sets the version for the whole repository. Run: claude plugin update minnel@minnel --scope project in $dr_dir/proj" 'in a worktree, checks the main checkout'"'"'s project-scope entry'
entries "project 0.12.0 $dr_dir/proj" "project 0.9.0 $dr_dir/wt"
dr_cwd=$dr_dir/wt doctor "$(idle project 0.9.0 "$dr_dir/proj")" 'in a worktree, its own entry is reported as deciding nothing'
dr_cwd=$dr_dir/wt doctor '!WARN  minnel@minnel' 'in a worktree, its own older entry is not a warning'
copy_at 0.9.0
dr_cwd=$dr_dir/wt doctor 'WARN  running copy: minnel 0.9.0' 'in a worktree, its own entry is not an install that loads' "$CP"
entries "project 0.12.0 $dr_dir/proj" "local 0.9.0 $dr_dir/wt"
dr_cwd=$dr_dir/wt doctor "$(idle local 0.9.0 "$dr_dir/proj" project)" 'in a worktree, a later local-scope entry for the worktree decides nothing'
# The first entry listed is the one to update, whichever folder the session is in.
dr_report() { # [env assignment...] — the whole report, as doctor runs it
  (cd "${dr_cwd:-$dr_dir/proj}" && env DR="$dr_dir" HOME="$dr_dir/home" PATH="$dr_dir/bin:$PATH" \
    CLAUDE_PROJECT_DIR="$dr_dir/proj" MINNEL_LATEST_VERSION=0.12.0 "$@" sh "$scripts/doctor.sh" 2>&1)
}
dr_line() { dr_report "$@" | grep '^WARN  minnel@minnel at project scope'; } # [env assignment...]
entries "project 0.9.0 $dr_dir/wt" "project 0.10.0 $dr_dir/proj"
install_lines 'the worktree'"'"'s entry listed first, from the main checkout' "$(dr_report)" \
  "$(in_first project "$dr_dir/wt" "$dr_dir/wt" 0.9.0)" "$(idle project 0.10.0 "$dr_dir/wt")"
install_lines 'the worktree'"'"'s entry listed first, from the worktree: the main checkout'"'"'s is not mentioned' \
  "$(dr_cwd=$dr_dir/wt dr_report)" "$(stale project 0.9.0) $(update project "$dr_dir/wt")"
entries "project 0.9.0 $dr_dir/gone" "project 0.9.0 $dr_dir/unrel" "project 0.9.0 $dr_dir/wt" "project 0.10.0 $dr_dir/proj"
install_lines 'the worktree'"'"'s entry before ours but not first in the list' "$(dr_report)" \
  "$(in_first project "$dr_dir/wt" "$dr_dir/wt" 0.9.0)" "$(idle project 0.10.0 "$dr_dir/wt")"
entries "project 0.10.0 $dr_dir/proj" "project 0.9.0 $dr_dir/wt"
update_advice 'ours listed before the worktree'"'"'s, from the main checkout' "$dr_dir/proj" "$(dr_line)"
dr_cwd=$dr_dir/wt doctor "The entry for $dr_dir/proj is listed first, so it sets the version for the whole repository. Run: claude plugin update minnel@minnel --scope project in $dr_dir/proj" 'ours listed before the worktree'"'"'s, from the worktree'
entries "project 0.9.0 $dr_dir/gone" "project 0.10.0 $dr_dir/proj"
update_advice 'an entry in front whose folder is gone doesn'"'"'t count' "$dr_dir/proj" "$(dr_line)"
entries "project 0.9.0 $dr_dir/unrel" "project 0.10.0 $dr_dir/proj"
update_advice 'an unrelated repository'"'"'s entry in front doesn'"'"'t count' "$dr_dir/proj" "$(dr_line)"
printf '[{"id":"minnel@other","scope":"project","version":"0.9.0","projectPath":"%s"},{"id":"minnel@minnel","scope":"project","version":"0.10.0","projectPath":"%s"}]\n' \
  "$dr_dir/wt" "$dr_dir/proj" > "$dr_dir/list.json"
update_advice 'another id'"'"'s entry in front doesn'"'"'t count' "$dr_dir/proj" "$(dr_line)"
printf '[{"id":"minnel@other","scope":"project","version":"0.9.0","projectPath":"%s"},{"id":"minnel@other","scope":"project","version":"0.10.0","projectPath":"%s"}]\n' \
  "$dr_dir/wt" "$dr_dir/proj" > "$dr_dir/list.json"
doctor "Run: claude plugin update minnel@other --scope project in $dr_dir/wt" 'the update names the entry'"'"'s own marketplace'
entries "project 0.9.0 $dr_dir/wt" "user 0.10.0"
doctor '0.10.0, but the latest release is 0.12.0. Run: claude plugin update minnel@minnel --scope user' 'a worktree'"'"'s project-scope entry in front doesn'"'"'t change the user-scope advice'
entries "project 0.9.0 $dr_dir/wt" "project 0.10.0 $dr_dir/proj" "user 0.10.0"
doctor 'Run: claude plugin update minnel@minnel --scope user' 'the user-scope advice stays when a project-scope entry decides'
entries "project 0.9.0 $dr_dir/wt" "project 0.12.0 $dr_dir/proj"
install_lines 'ours up to date behind a stale worktree entry: warns about the worktree'"'"'s' "$(dr_report)" \
  "$(in_first project "$dr_dir/wt" "$dr_dir/wt" 0.9.0)" "$(idle project 0.12.0 "$dr_dir/wt")"
git -C "$dr_dir" init -q "my proj"
git -C "$dr_dir/my proj" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m init
git -C "$dr_dir/my proj" worktree add -q -b spaced "$dr_dir/my wt" 2>/dev/null
entries "project 0.9.0 $dr_dir/my wt" "project 0.10.0 $dr_dir/my proj"
install_lines 'a main checkout with a space in its path' \
  "$(dr_cwd="$dr_dir/my proj" dr_report "CLAUDE_PROJECT_DIR=$dr_dir/my proj")" \
  "$(in_first project "$dr_dir/my wt" "$dr_dir/my wt" 0.9.0)" "$(idle project 0.10.0 "$dr_dir/my wt")"
entries "user 0.12.0"
printf '# P\n\n## Definition of Done\n- x\n\n## Working agreement\n- y\n' > "$dr_dir/proj/CLAUDE.md"
doctor 'OK    Definition of Done: a section in CLAUDE.md' 'a Definition of Done section in CLAUDE.md'
doctor 'OK    working agreement: a section in CLAUDE.md' 'a working agreement section in CLAUDE.md'
mkdir -p "$dr_dir/proj/.claude/rules" && printf '# DoD\n' > "$dr_dir/proj/.claude/rules/definition-of-done.md"
printf -- '---\npaths: ["src/**"]\n---\n# WA\n' > "$dr_dir/proj/.claude/rules/working-agreement.md"
doctor 'OK    Definition of Done: .claude/rules/definition-of-done.md' 'a Definition of Done rules file'
doctor 'WARN  working agreement: .claude/rules/working-agreement.md has a paths: line' 'a working agreement scoped by paths:'
printf '# WA\n\npaths: in the body is fine\n' > "$dr_dir/proj/.claude/rules/working-agreement.md"
doctor 'OK    working agreement: .claude/rules/working-agreement.md' 'a working agreement rules file without paths:'
rm "$dr_dir/proj/CLAUDE.md" "$dr_dir/proj/.claude/rules/working-agreement.md"
doctor 'WARN  working agreement: not found' 'no working agreement'
doctor 'OK    agent memory: .claude/agent-memory/ is not ignored' 'agent memory not ignored'
# The paths file. DoD: whatever the cases above left under .claude/rules/ is put aside.
pj="$dr_dir/proj/.claude/minnel.json"; mkdir -p "$dr_dir/proj/.claude/rules" "$dr_dir/proj/work/plans"
rm -f "$dr_dir/proj/.claude/rules/definition-of-done.md" "$pj"; : > "$dr_dir/proj/work/dod.md"; : > "$dr_dir/proj/work/b.md"
doctor '!paths file' 'paths file: none, and nothing said'
printf '{"definitionOfDone":"./work/dod.md","backlog":"work/b.md/","plans":"work//./plans/","planPointer":"work/b.md","changelog":"work/b.md"}\n' > "$pj"
doctor 'OK    paths file: .claude/minnel.json' 'paths file: every path exists'
doctor 'OK    Definition of Done: work/dod.md' 'paths file: the Definition of Done it names'
printf '{"definitionOfDone":"work/gone.md"}\n' > "$pj"
doctor "WARN  Definition of Done: .claude/minnel.json names work/gone.md, which doesn't exist. Correct the path, or remove definitionOfDone to use .claude/rules/definition-of-done.md." 'paths file: a Definition of Done that is missing'
printf '{"backlog":"work/gone.md"}\n' > "$pj"
doctor "WARN  paths file: .claude/minnel.json sets backlog to work/gone.md, which doesn't exist. Correct the path, or remove the key to use the default." 'paths file: a file that is missing'
doctor '!OK    paths file' 'paths file: no OK beside a WARN'
printf '{"plans":"work/b.md"}\n' > "$pj"
doctor "WARN  paths file: .claude/minnel.json sets plans to work/b.md, which doesn't exist." 'paths file: plans must be a folder'
printf '{"backlog":"work/plans"}\n' > "$pj"
doctor "WARN  paths file: .claude/minnel.json sets backlog to work/plans, which doesn't exist." 'paths file: backlog must be a file'
printf '{"backlogs":"work/b.md"}\n' > "$pj"
doctor 'WARN  paths file: .claude/minnel.json has an unknown key, "backlogs".' 'paths file: an unknown key'
printf '{"my key":"work/b.md"}\n' > "$pj"
doctor 'WARN  paths file: .claude/minnel.json has an unknown key, "my key".' 'paths file: an unknown key with a space'
for bad in '"/etc/hosts"' '"../b.md"' '"work/../../b.md"' '"work/$(id).md"' '"."' '""' '" work/b.md"' '"work/b.md "' '"work/b.md /"' 7; do
  printf '{"backlog":%s}\n' "$bad" > "$pj"
  doctor "WARN  paths file: backlog in .claude/minnel.json is $bad, so the default applies. Give a path relative to the project, with no .., no space at either end, and only letters, digits, spaces and . _ / -." "paths file: backlog $bad is reported as ignored"
done
for bad in '{"backlog":' '["work/b.md"]' '{} {}' ''; do
  printf '%s\n' "$bad" > "$pj"
  doctor 'WARN  paths file: .claude/minnel.json is not one JSON object, so every default path applies. Correct it, or delete it to use the defaults.' "paths file: '$bad' is reported"
done
printf '{"backlog":"work/b.md"}\n' > "$pj"
printf '.claude/agent-memory/\n' > "$dr_dir/proj/.gitignore"
doctor 'WARN  agent memory: git ignores .claude/agent-memory/' 'agent memory ignored'
rm -rf "$dr_dir/proj/.git"
doctor 'SKIP  agent memory: the project is not a git repository' 'a project outside git'
entries "project 0.10.0 $dr_dir/proj"
doctor "--scope project in $dr_dir/proj" 'a project outside git: its project-scope entry is checked'
entries "project 0.9.0 $dr_dir/other" "project 0.10.0 $dr_dir/proj"
update_advice 'a project outside git: another folder'"'"'s entry in front doesn'"'"'t count' "$dr_dir/proj" "$(dr_line)"
doctor 'OK    jq: on PATH' 'jq on PATH'
mkdir "$dr_dir/nojq"; for t in sh awk sed grep git cut head sort tail dirname env cat; do
  ln -s "$(command -v "$t")" "$dr_dir/nojq/$t"; done
out=$(cd "$dr_dir/proj" && env -i HOME="$dr_dir/home" DR="$dr_dir" PATH="$dr_dir/bin:$dr_dir/nojq" \
  CLAUDE_PROJECT_DIR="$dr_dir/proj" "$dr_dir/nojq/sh" "$scripts/doctor.sh" 2>&1); rc=$?
[[ "$rc" = 0 && "$out" == *"WARN  jq: not on PATH"* && "$out" == *"SKIP  install checks: they read the CLI's JSON with jq"* ]] &&
  echo "ok   doctor.sh  no jq: warns and skips the install checks" ||
  { echo "FAIL doctor.sh  no jq: warns and skips the install checks: got rc $rc '$out'"; fail=1; }
[[ "$out" == *"SKIP  paths file: "* ]] && echo "ok   doctor.sh  no jq: skips the paths file" ||
  { echo "FAIL doctor.sh  no jq: skips the paths file: got '$out'"; fail=1; }
rm -rf "$dr_dir"
fi

# check-hook.sh: the PostToolUse check. The test command logs the folder it ran in to $CK_LOG.
if want check-hook.sh; then
ck_dir=$(cd -P -- "$(scratch)" && pwd -P)
mkdir -p "$ck_dir/proj/src" "$ck_dir/unrel" "$ck_dir/nogit/sub" "$ck_dir/elsewhere"
git -C "$ck_dir/proj" init -q && git -C "$ck_dir/proj" -c user.name=t -c user.email=t@example.com \
  commit -q --allow-empty -m init && git -C "$ck_dir/unrel" init -q
git -C "$ck_dir/proj" worktree add -q "$ck_dir/wt" 2>/dev/null
# mono: a repository whose project is its sub/ folder, with a worktree of its own.
mkdir -p "$ck_dir/mono/sub/src" "$ck_dir/mono/other" && git -C "$ck_dir/mono" init -q &&
  : > "$ck_dir/mono/sub/src/a.py" && git -C "$ck_dir/mono" add sub/src/a.py &&
  git -C "$ck_dir/mono" -c user.name=t -c user.email=t@example.com commit -q -m init &&
  git -C "$ck_dir/mono" worktree add -q "$ck_dir/monowt" 2>/dev/null
export CK_LOG="$ck_dir/log"
ck_pass='pwd -P >> "$CK_LOG"'
ck_fail='pwd -P >> "$CK_LOG"; seq 1 20; seq 21 40 >&2; exit 3'
ckhook() { # want-rc context-substring|"" stderr-substring|"" ran-in|"" file label [env assignment...]
  # The input's cwd is the project unless CK_CWD names another folder. Output on stdout must be
  # PostToolUse additionalContext; the context it carries is left in $ck_dir/ctx.
  local want=$1 wout=$2 werr=$3 wran=$4 file=$5 label=$6 out err rc ran ctx; shift 6
  : > "$CK_LOG"
  out=$(jq -cn --arg f "$file" --arg c "${CK_CWD:-$ck_dir/proj}" '{tool_name:"Edit", cwd:$c, tool_input:{file_path:$f}}' |
    env CLAUDE_PROJECT_DIR="$ck_dir/proj" "$@" ./check-hook.sh 2>"$ck_dir/err"); rc=$?
  err=$(cat "$ck_dir/err"); ran=$(cat "$CK_LOG")
  ctx=$(printf '%s' "$out" |
    jq -r 'select(.hookSpecificOutput.hookEventName == "PostToolUse") | .hookSpecificOutput.additionalContext' 2>/dev/null)
  printf '%s\n' "$ctx" > "$ck_dir/ctx"
  local good=1
  [ "$rc" = "$want" ] || good=
  if [ -n "$wout" ]; then [[ "$ctx" == *"$wout"* ]] || good=; else [ -z "$out" ] || good=; fi
  [ -z "$werr" ] || [[ "$err" == *"$werr"* ]] || good=
  [ "$ran" = "$wran" ] || good=
  if [ -n "$good" ]; then echo "ok   check-hook.sh  $label"
  else echo "FAIL check-hook.sh  $label: got rc $rc, ran in '$ran', out '$out', err '${err:0:120}'"; fail=1; fi
}
p=$ck_dir/proj
ckhook 0 '' '' '' "$p/src/a.py" 'no command set: runs nothing'
ckhook 0 '' '' "$p" "$p/src/a.py" 'a pass is silent' MINNEL_CHECK_COMMAND="$ck_pass"
ckhook 0 'Check failed (exit 3): pwd' '' "$p" "$p/src/a.py" 'a failure exits 0 with context naming the command' MINNEL_CHECK_COMMAND="$ck_fail"
[ ! -s "$ck_dir/err" ] && echo "ok   check-hook.sh  a failure prints nothing on stderr" ||
  { echo "FAIL check-hook.sh  a failure prints nothing on stderr"; fail=1; }
ckhook 0 'meant to fail until a later step' '' "$p" "$p/src/a.py" 'a failure says a change may be red until a later step' MINNEL_CHECK_COMMAND="$ck_fail"
[[ "$(sed -n 2p "$ck_dir/ctx")" == *'meant to fail'* ]] && echo "ok   check-hook.sh  the carry-on line comes before the output" ||
  { echo "FAIL check-hook.sh  the carry-on line comes before the output"; fail=1; }
ckhook 0 $'\n11\n12' '' "$p" "$p/src/a.py" 'a failure shows the last 30 lines of output, stderr included' MINNEL_CHECK_COMMAND="$ck_fail"
[[ "$(cat "$ck_dir/ctx")" != *$'\n10\n'* ]] && echo "ok   check-hook.sh  a failure leaves out earlier lines" ||
  { echo "FAIL check-hook.sh  a failure leaves out earlier lines"; fail=1; }
ckhook 0 '' '' '' "$p/src/a.py" 'no command set after a failure: still nothing'
ckhook 0 'The check passes again' '' "$p" "$p/src/a.py" 'the first pass after a failure says so' MINNEL_CHECK_COMMAND="$ck_pass"
ckhook 0 '' '' "$p" "$p/src/a.py" 'the pass after that is silent' MINNEL_CHECK_COMMAND="$ck_pass"
ckhook 0 '' '' "$p" src/a.py 'a relative path is read against cwd' MINNEL_CHECK_COMMAND="$ck_pass"
# The root: an edit in a worktree runs the check there, with a failure mark of its own; an edit in
# an unrelated repository or outside any runs nothing; a project outside git runs in the project.
ckhook 0 'Check failed' '' "$ck_dir/wt" "$ck_dir/wt/a.py" 'an edit in a worktree runs in the worktree' MINNEL_CHECK_COMMAND="$ck_fail"
ckhook 0 '' '' "$p" "$p/src/a.py" 'the worktree'"'"'s failure is not the main checkout'"'"'s' MINNEL_CHECK_COMMAND="$ck_pass"
ckhook 0 'The check passes again' '' "$ck_dir/wt" "$ck_dir/wt/a.py" 'the worktree keeps its own failure mark' MINNEL_CHECK_COMMAND="$ck_pass"
CK_CWD=$ck_dir/wt ckhook 0 'Check failed' '' "$ck_dir/wt" a.py 'a relative path is read against cwd, not the project' MINNEL_CHECK_COMMAND="$ck_fail"
ckhook 0 'The check passes again' '' "$ck_dir/wt" "$ck_dir/wt/a.py" 'then a pass in the worktree says so' MINNEL_CHECK_COMMAND="$ck_pass"
m=$ck_dir/mono
ckhook 0 'Check failed' '' "$m/sub" "$m/sub/src/a.py" 'a project in a subfolder: runs in the subfolder' MINNEL_CHECK_COMMAND="$ck_fail" CLAUDE_PROJECT_DIR="$m/sub"
ckhook 0 '' '' '' "$m/other/a.py" 'a project in a subfolder: an edit beside it runs nothing' MINNEL_CHECK_COMMAND="$ck_fail" CLAUDE_PROJECT_DIR="$m/sub"
ckhook 0 'Check failed' '' "$ck_dir/monowt/sub" "$ck_dir/monowt/sub/src/a.py" 'a project in a subfolder: a worktree runs in its subfolder' MINNEL_CHECK_COMMAND="$ck_fail" CLAUDE_PROJECT_DIR="$m/sub"
mkdir "$ck_dir/nojq"; for t in sh git dirname cat tail seq; do ln -s "$(command -v "$t")" "$ck_dir/nojq/$t"; done
: > "$CK_LOG"
printf '{"cwd":"%s","tool_input":{"file_path":"%s"}}' "$p" "$p/src/a.py" | env PATH="$ck_dir/nojq" \
  CLAUDE_PROJECT_DIR="$p" MINNEL_CHECK_COMMAND="$ck_fail" "$ck_dir/nojq/sh" ./check-hook.sh >/dev/null 2>&1; rc=$?
[ "$rc" = 0 ] && [ ! -s "$CK_LOG" ] && echo "ok   check-hook.sh  no jq: runs nothing" ||
  { echo "FAIL check-hook.sh  no jq: runs nothing: got rc $rc, ran in '$(cat "$CK_LOG")'"; fail=1; }
ckhook 0 '' '' '' "$ck_dir/unrel/a.py" 'an edit in an unrelated repository runs nothing' MINNEL_CHECK_COMMAND="$ck_fail"
ckhook 0 '' '' '' "$ck_dir/elsewhere/a.py" 'an edit outside any repository runs nothing' MINNEL_CHECK_COMMAND="$ck_fail"
ckhook 0 'Check failed' '' "$ck_dir/nogit" "$ck_dir/nogit/sub/a.py" 'a project outside git runs in the project' MINNEL_CHECK_COMMAND="$ck_fail" CLAUDE_PROJECT_DIR="$ck_dir/nogit"
ckhook 0 '' '' "$ck_dir/nogit" "$ck_dir/nogit/sub/a.py" 'outside git, a pass after a failure is silent' MINNEL_CHECK_COMMAND="$ck_pass" CLAUDE_PROJECT_DIR="$ck_dir/nogit"
ckhook 0 '' '' '' "$ck_dir/elsewhere/a.py" 'a project outside git: an edit outside it runs nothing' MINNEL_CHECK_COMMAND="$ck_fail" CLAUDE_PROJECT_DIR="$ck_dir/nogit"
ckhook 0 $'"$CK_LOG"; printf \'%s\\n\' \'a b\'; false' '' "$p" "$p/src/a.py" 'the command is printed as text' MINNEL_CHECK_COMMAND=$'pwd -P >> "$CK_LOG"; printf \'%s\\n\' \'a b\'; false'
ck_edited='pwd -P >> "$CK_LOG"; printf "edited=[%s]\n" "$MINNEL_EDITED_FILE"; false'
ckhook 0 "edited=[$p/src/a.py]" '' "$p" "$p/src/a.py" 'the command gets the edited file in MINNEL_EDITED_FILE' MINNEL_CHECK_COMMAND="$ck_edited"
ckhook 0 "edited=[$p/src/a.py]" '' "$p" src/a.py 'MINNEL_EDITED_FILE is absolute for a relative path' MINNEL_CHECK_COMMAND="$ck_edited"
ckhook 0 'edited=[]' '' "$p" '' 'MINNEL_EDITED_FILE is empty when the input names no file' MINNEL_CHECK_COMMAND="$ck_edited"
ckhook 0 "edited=[$ck_dir/wt/a.py]" '' "$ck_dir/wt" "$ck_dir/wt/a.py" 'MINNEL_EDITED_FILE names the file in a worktree' MINNEL_CHECK_COMMAND="$ck_edited"
ckhook 0 'tail-end' '' "$p" "$p/src/a.py" 'a failure with long lines keeps its last line' MINNEL_CHECK_COMMAND='pwd -P >> "$CK_LOG"; i=0; while [ $i -lt 30 ]; do printf "%0999d\n" 0; i=$((i+1)); done; echo tail-end; false'
[ "$(awk 'length($0) > 300' "$ck_dir/ctx" | wc -l | tr -d ' ')" = 0 ] && echo "ok   check-hook.sh  a failure cuts each output line to 250 characters" ||
  { echo "FAIL check-hook.sh  a failure cuts each output line to 250 characters"; fail=1; }
rm -rf "$ck_dir"
fi

# update-check.sh: the session-start notice of a newer release, against a throwaway plugin root
# (version 0.13.0), data folder, and a stub git that logs each call and lists v0.14.0 as latest.
if want update-check.sh; then
uc_dir=$(scratch); mkdir -p "$uc_dir/plugin/.claude-plugin" "$uc_dir/bin" "$uc_dir/data"
printf '{"name":"minnel","displayName":"Minnel","version":"0.13.0","repository":"https://example.invalid/m"}\n' \
  > "$uc_dir/plugin/.claude-plugin/plugin.json"
cat > "$uc_dir/bin/git" <<'EOF'
#!/bin/sh
printf '%s\n' "$*" >> "$UC_LOG"
sleep "${UC_GIT_SLEEP:-0}"
[ -n "${UC_GIT_FAIL:-}" ] && exit 128
printf 'x\trefs/tags/v0.9.0\nx\trefs/tags/v0.14.0\nx\trefs/tags/v0.10.0\n'
EOF
chmod +x "$uc_dir/bin/git"
cache=$uc_dir/data/latest-release
upd() { # want-substring|"" label [env assignment...]
  local want=$1 label=$2 out rc; shift 2
  out=$(env CLAUDE_PLUGIN_ROOT="$uc_dir/plugin" CLAUDE_PLUGIN_DATA="$uc_dir/data" \
    PATH="$uc_dir/bin:$PATH" UC_LOG="$uc_dir/git.log" "$@" sh ./update-check.sh </dev/null 2>&1); rc=$?
  if [ "$rc" = 0 ] && { { [ -z "$want" ] && [ -z "$out" ]; } || { [ -n "$want" ] && [[ "$out" == *"$want"* ]]; }; }; then
    echo "ok   update-check.sh  $label"
  else echo "FAIL update-check.sh  $label: want '${want:-no output}', got rc $rc '$out'"; fail=1; fi
}
uc_calls() { [ -f "$uc_dir/git.log" ] && wc -l < "$uc_dir/git.log" | tr -d ' ' || echo 0; }
uc_expect() { # condition-result label
  if [ "$1" = 0 ]; then echo "ok   update-check.sh  $2"; else echo "FAIL update-check.sh  $2"; fail=1; fi
}
upd '{"systemMessage":"Minnel 0.14.0 is out; this session runs 0.13.0.' 'a newer release: a notice for the user' MINNEL_LATEST_VERSION=0.14.0
upd '/minnel:doctor gives the update command' 'the notice points to the doctor' MINNEL_LATEST_VERSION=0.14.0
out=$(env CLAUDE_PLUGIN_ROOT="$uc_dir/plugin" MINNEL_LATEST_VERSION=0.14.0 sh ./update-check.sh </dev/null)
[[ "$out" != *additionalContext* ]]; uc_expect $? 'outside the desktop app, nothing for Claude'
upd '"additionalContext":"Tell the user once, at the start of your first reply: Minnel 0.14.0 is out' 'in the desktop app, Claude passes it on' MINNEL_LATEST_VERSION=0.14.0 CLAUDE_CODE_ENTRYPOINT=claude-desktop
upd '' 'the same release: nothing' MINNEL_LATEST_VERSION=0.13.0
upd '' 'an older release, compared as numbers: nothing' MINNEL_LATEST_VERSION=0.9.0
upd '0.13.1 is out' 'a newer patch release' MINNEL_LATEST_VERSION=0.13.1
upd '0.13.0.1 is out' 'a newer release with more parts than this one' MINNEL_LATEST_VERSION=0.13.0.1
upd '' 'MINNEL_UPDATE_CHECK=off: nothing' MINNEL_LATEST_VERSION=0.14.0 MINNEL_UPDATE_CHECK=off
out=$(env -u CLAUDE_PLUGIN_DATA CLAUDE_PLUGIN_ROOT="$uc_dir/plugin" PATH="$uc_dir/bin:$PATH" \
  UC_LOG="$uc_dir/git.log" sh ./update-check.sh </dev/null 2>&1)
[ -z "$out" ] && [ "$(uc_calls)" = 0 ]; uc_expect $? 'no data folder: nothing, and no lookup'
mkdir -p "$uc_dir/norepo/.claude-plugin" && printf '{"name":"minnel","version":"0.13.0"}\n' > "$uc_dir/norepo/.claude-plugin/plugin.json"
upd '' 'no repository in plugin.json: nothing' CLAUDE_PLUGIN_ROOT="$uc_dir/norepo"
sleep 1; [ "$(uc_calls)" = 0 ]; uc_expect $? 'no repository in plugin.json: no lookup'
printf '0.15.0\n' > "$cache"
upd 'Minnel 0.15.0 is out' 'a fresh cache gives the latest release'
sleep 1; [ "$(uc_calls)" = 0 ]; uc_expect $? 'a fresh cache: no lookup'
printf '99.0.0 junk\n' > "$cache"
upd '' 'a cache that holds no version number: nothing'
# A stale cache: the hook answers from it at once, and refreshes it in the background.
printf '0.12.0\n' > "$cache" && touch -t 202001010000 "$cache"
start=$SECONDS
upd '' 'a stale cache still answers, with no notice for an older release' UC_GIT_SLEEP=3
[ $((SECONDS - start)) -le 1 ]; uc_expect $? 'the hook does not wait for the lookup'
for _ in 1 2 3 4 5 6 7 8 9 10; do [ "$(cat "$cache")" = 0.14.0 ] && break; sleep 1; done
[ "$(cat "$cache")" = 0.14.0 ]; uc_expect $? 'a stale cache is refreshed with the highest tag'
grep -q '^ls-remote --tags --refs https://example.invalid/m v\*$' "$uc_dir/git.log"; uc_expect $? 'the lookup reads the repository plugin.json names'
upd 'Minnel 0.14.0 is out' 'the next session uses the refreshed cache'
# A failed lookup keeps the cached version and isn't retried before the next day.
rm -f "$uc_dir/git.log"; printf '0.12.0\n' > "$cache" && touch -t 202001010000 "$cache"
upd '' 'a failed lookup: nothing' UC_GIT_FAIL=1
upd '' 'after a failed lookup, the next session' UC_GIT_FAIL=1
sleep 1
[ "$(uc_calls)" = 1 ] && [ "$(cat "$cache")" = 0.12.0 ]; uc_expect $? 'a failed lookup runs once a day and keeps the cache'
rm -r "$uc_dir/data"; rm -f "$uc_dir/git.log"
upd '' 'no cache yet: nothing this session'
for _ in 1 2 3 4 5; do [ -s "$cache" ] && break; sleep 1; done
[ "$(cat "$cache" 2>/dev/null)" = 0.14.0 ]; uc_expect $? 'no data folder yet: the lookup makes it and fills the cache'
rm -rf "$uc_dir"
fi
# memory-folders.sh: a throwaway projects folder, one project folder for each behaviour. A
# folder's name spells its project's path, as nm does: paths from a transcript are under
# $mf_dir, and names resolved without one are looked up under $mf_dir/root, never under "/".
if want memory-folders.sh; then
mf_dir=$(scratch) && mf="$mf_dir/home/.claude/projects"
nm() { printf '%s' "$1" | sed 's/[^A-Za-z0-9]/-/g'; }
mf_cwd() { # project transcript cwd... — a transcript whose first line has no cwd, then one line a cwd
  local f="$1/$2.jsonl"; case "$f" in /*) ;; *) f="$mf/$f" ;; esac; shift 2
  printf '%s\n' '{"type":"summary","leafUuid":"x"}' > "$f"
  for c in "$@"; do printf '{"type":"user","cwd":"%s","sessionId":"s"}\n' "$c" >> "$f"; done
}
old() { touch -t 202001010000 "$@"; }
ago() { date -v-"$1"d +%Y%m%d%H%M 2>/dev/null || date -d "$1 days ago" +%Y%m%d%H%M; }   # BSD, then GNU
mkdir -p "$mf_dir/live" "$mf_dir/live2" "$mf_dir/pre/fer" "$mf_dir/fi/ve" "$mf_dir/tw-o" "$mf_dir/tw/o" \
  "$mf_dir/sib" "$mf_dir/sub" "$mf_dir/near" "$mf_dir/up" "$mf_dir/empty-home" "$mf_dir/no-projects" \
  "$mf_dir/par/kid" "$mf_dir/sp ace" "$mf_dir/gl[ob]" "$mf_dir/root/gone/b" "$mf_dir/root/proj/a_" \
  "$mf_dir/root/proj/a" "$mf_dir/root/lock/in" "$mf_dir/root/tr /x" \
  "$mf_dir/root/usr/bin" "$mf_dir/root/my/app" "$mf_dir/root/my-app/.hidden/x y" "$mf_dir/root/x/other" \
  "$mf_dir/root/e/f/g/h" "$mf_dir/root/e-f/g/h" "$mf_dir/root/e-f-g/h" "$mf_dir/root/e-f-g-h" \
  "$mf_dir/root/am-b" "$mf_dir/root/am/b" "$mf_dir/root/dotx" "$mf_dir/root/tests" "$mf_dir/root/b/.b/c" "$mf_dir/root/p/.r" \
  "$mf_dir/alt/-alt-one/memory" "$mf_dir/home/alt2/-alt-two/memory"
touch "$mf_dir/root/fi-le"
A=$(nm "$mf_dir/live") B=$(nm "$mf_dir/nowhere") C=$(nm "$mf_dir/live2") D=$(nm "$mf_dir/pre-fer")
E=$(nm "$mf_dir/fi-ve") M=$(nm "$mf_dir/tw-o") N=$(nm "$mf_dir/go-ne") S=$(nm "$mf_dir/sib")
U=$(nm "$mf_dir/sub") V=$(nm "$mf_dir/near") P=$(nm "$mf_dir/par") SP=$(nm "$mf_dir/sp ace")
G=$(nm "$mf_dir/gl[ob]")
# A: an index naming one.md, -dash.md, v1.2.md, bare.md at the start of a line, later.md the
# second time the line holds it, and a note with a backslash in its name; notes it doesn't name
# (o.e.md would match "one.md" as a pattern; ne.md, 2.md, testing.md, b.md, c.md and d.md each
# end a longer name after a letter, ".", "_", a digit, a capital and "-"; rep.md is there twice
# with nothing between); a .git; a fresh transcript.
mkdir -p "$mf/$A/memory/.git"
printf '%s\n' '- [One](one.md) — a hook' '-n starts with a dash, holds a back\slash and %s' \
  '- [Dash](-dash.md) — named with a leading dash' '- [V](v1.2.md)' 'bare.md starts its line' \
  '- xlater.md, and later.md again' \
  '- [More](feedback_testing.md) (a9b.md) (Xc.md) (my-d.md) (q\n.md) xrep.mdrep.md' > "$mf/$A/memory/MEMORY.md"
for n in one two -dash o.e ne 2 v1.2 bare later feedback_testing a9b Xc my-d 'q\n' testing b c d rep; do
  touch "$mf/$A/memory/$n.md"
done
mf_cwd "$A" t1 "$mf_dir/live" "$mf_dir/second-cwd-in-the-file"
# B: an index alone, a transcript whose cwd is gone, everything old but a file of another kind.
mkdir -p "$mf/$B/memory"
printf '%s\n' '- nothing here' > "$mf/$B/memory/MEMORY.md"
mf_cwd "$B" t1 "$mf_dir/nowhere"
old "$mf/$B/memory/MEMORY.md" "$mf/$B/t1.jsonl"
touch "$mf/$B/fresh.txt" "$mf/$B/memory/fresh.txt"
# C: the cwd is a worktree of live2, written with spaces round the colon.
mkdir -p "$mf/$C/memory"
touch "$mf/$C/memory/MEMORY.md"
printf '{"type":"user","cwd" : "%s"}\n' "$mf_dir/live2/.claude/worktrees/wt" > "$mf/$C/t1.jsonl"
# D: the newest transcript's cwd (pre-fer) is gone, an older one's (pre/fer) exists; both spell
# the name. Only the newest is fresh.
mkdir -p "$mf/$D/memory"
touch "$mf/$D/memory/MEMORY.md"
mf_cwd "$D" t-new "$mf_dir/pre-fer"
mf_cwd "$D" t-old "$mf_dir/pre/fer"
old "$mf/$D/memory/MEMORY.md" "$mf/$D/t-old.jsonl"
# E: the five newest transcripts name a folder that is gone; the sixth, the oldest and the first
# by name, one that exists.
mkdir -p "$mf/$E/memory"
touch "$mf/$E/memory/MEMORY.md"
for n in 1 2 3 4 5; do mf_cwd "$E" "t$n" "$mf_dir/fi-ve"; touch -t "20200101000$((n + 1))" "$mf/$E/t$n.jsonl"; done
mf_cwd "$E" t0 "$mf_dir/fi/ve"; touch -t 202001010001 "$mf/$E/t0.jsonl"
# M: both transcripts name a folder that exists. N: both name one that is gone.
mkdir -p "$mf/$M/memory" "$mf/$N/memory"
touch "$mf/$M/memory/MEMORY.md" "$mf/$N/memory/MEMORY.md"
mf_cwd "$M" t-new "$mf_dir/tw-o"; mf_cwd "$M" t-old "$mf_dir/tw/o"; old "$mf/$M/t-old.jsonl"
mf_cwd "$N" t-new "$mf_dir/go-ne"; mf_cwd "$N" t-old "$mf_dir/go/ne"; old "$mf/$N/t-old.jsonl"
# SP: a cwd with a space in it.
mkdir -p "$mf/$SP/memory"; touch "$mf/$SP/memory/MEMORY.md"; mf_cwd "$SP" t1 "$mf_dir/sp ace"
# LG: a path past 200 characters, whose folder is named with its first 200 and a suffix;
# everything in it is old, and a worktree's folder, named with the same 200 and another suffix,
# has a fresh transcript. LG2: the same kind of name, and a transcript whose cwd holds the
# name's letters after two others. EX: a name of exactly 200 characters,
# and a transcript whose cwd only starts as the name does.
mf_pad() { awk -v n="$1" 'BEGIN { while (n-- > 0) printf "b"; print "" }'; }
mf_long="$mf_dir/long/$(mf_pad 210)/p"; mkdir -p "$mf_long"
LG="$(nm "$mf_long" | cut -c1-200)-abc123" LG2="$(nm "$mf_dir/else/$(mf_pad 210)/q" | cut -c1-200)-def456"
mf_ex="$mf_dir/mid/$(mf_pad $((200 - ${#mf_dir} - 13)))/one-two"; EX=$(nm "$mf_ex")
[ "${#EX}" = 200 ] || { echo "FAIL memory-folders.sh  fixture: a name of 200 characters, got ${#EX}"; fail=1; }
for n in "$LG" "$LG2" "$EX"; do mkdir -p "$mf/$n/memory"; touch "$mf/$n/memory/MEMORY.md"; done
mf_cwd "$LG" t1 "$mf_long"; mf_cwd "$LG2" t1 "/zz$mf_dir/else/$(mf_pad 210)/q"; mf_cwd "$EX" t1 "${mf_ex}three"
old "$mf/$LG/memory/MEMORY.md" "$mf/$LG/t1.jsonl"
mkdir -p "$mf/${LG%-*}-wt9999"; mf_cwd "${LG%-*}-wt9999" t1 "$mf_long/.claude/worktrees/w"
# -usr-bin: no transcript and no index; the name spells a folder under the root. A note in a
# subfolder isn't counted.
mkdir -p "$mf/-usr-bin/memory/sub"
touch "$mf/-usr-bin/memory/a.md" "$mf/-usr-bin/memory/b.md" "$mf/-usr-bin/memory/sub/deep.md"
# Names resolved under the root: a path with a hyphen, a dot and a space, beside my/app, which
# spells the start of the name and leads nowhere; a name two paths spell; one a file spells; one
# nothing spells, with a transcript that has no cwd; two that "." and ".." would spell; one
# spelt only from its third letter (b/.b/c); one spelt only if "p" could stand for "pq" (p/.r); two
# that end in a dash, one beside a folder its name spells without the dash (gone/b) and one
# spelt by a_ and not by a; one whose path has a part ending in a space; one behind a folder
# that can't be read (lock, unless root runs this); one four paths spell, the second found only
# after two more folders are listed, so a reader that stopped at the first would be gone by
# then; one whose transcript began in another folder; one with no leading dash; and a cwd with
# a JSON escape, in a folder whose name it would spell.
for n in -my-app--hidden-x-y -am-b -fi-le -f-unknown-x ---dotx ----up -zz-b-c -e-f-g-h -pq-r -gone-b- -proj-a- -tr--x -lock-in -x-other tests C--Users-x; do
  mkdir -p "$mf/$n/memory"; touch "$mf/$n/memory/MEMORY.md"
done
printf '%s\n' '{"type":"summary"}' > "$mf/-f-unknown-x/t1.jsonl"
mf_cwd -x-other t1 "$mf_dir/live"
printf '%s\n' '{"cwd":"C:\\Users\\x"}' > "$mf/C--Users-x/t1.jsonl"
# -age-old: an index 45 days old. -age-new: one 20 days old.
mkdir -p "$mf/-age-old/memory" "$mf/-age-new/memory"
touch -t "$(ago 45)" "$mf/-age-old/memory/MEMORY.md"; touch -t "$(ago 20)" "$mf/-age-new/memory/MEMORY.md"
# tests is old, and tests-x beside it has a fresh transcript: with no path, no sibling counts.
old "$mf/tests/memory/MEMORY.md"
mkdir -p "$mf/tests-x"; mf_cwd tests-x t1 "$mf_dir/live"
# S, U and V: everything old. S has a worktree's folder beside it with two fresh transcripts. U
# has a subfolder's, whose newest transcript began under U's path and whose older one, the first
# by name, began elsewhere. V has the folder of another project whose path starts the same. P
# has a subfolder's that holds a note and no index, so is a project of its own. G's path holds a
# glob pattern, and it has a subfolder's. U's subfolder has an empty memory folder.
for n in "$S" "$U" "$V" "$P" "$G"; do
  mkdir -p "$mf/$n/memory"; touch "$mf/$n/memory/MEMORY.md"; old "$mf/$n/memory/MEMORY.md"
done
mf_cwd "$S" t1 "$mf_dir/sib"; mf_cwd "$U" t1 "$mf_dir/sub"; mf_cwd "$V" t1 "$mf_dir/near"
mf_cwd "$P" t1 "$mf_dir/par"; mf_cwd "$G" t1 "$mf_dir/gl[ob]"
old "$mf/$S/t1.jsonl" "$mf/$U/t1.jsonl" "$mf/$V/t1.jsonl" "$mf/$P/t1.jsonl" "$mf/$G/t1.jsonl"
mkdir -p "$mf/$S--claude-worktrees-w" "$mf/$U-pkg/memory" "$mf/$V-by" "$mf/$P-kid/memory" "$mf/$G-sub"
touch "$mf/$P-kid/memory/n.md"; mf_cwd "$P-kid" t1 "$mf_dir/par/kid"; mf_cwd "$G-sub" t1 "$mf_dir/gl[ob]/sub"
mf_cwd "$S--claude-worktrees-w" t1 "$mf_dir/sib/.claude/worktrees/w"
mf_cwd "$S--claude-worktrees-w" t2 "$mf_dir/sib/.claude/worktrees/w"
mf_cwd "$U-pkg" t1 "$mf_dir/sub/pkg"
mf_cwd "$U-pkg" t0 "$mf_dir/live"; old "$mf/$U-pkg/t0.jsonl"
mf_cwd "$V-by" t1 "$mf_dir/near-by"
# h-empty and j-other: memory folders with no index and no note. i-nomem: no memory folder.
mkdir -p "$mf/-h-empty/memory" "$mf/-i-nomem" "$mf/-j-other/memory"
touch "$mf/-j-other/memory/notes.txt"
# k-long: an index of 203 lines.
mkdir -p "$mf/-k-long/memory"
awk 'BEGIN { for (i = 1; i <= 203; i++) print "- line " i " of the index" }' > "$mf/-k-long/memory/MEMORY.md"
# l-deep: everything old but a file below the two levels read.
mkdir -p "$mf/-l-deep/memory/.git"
touch "$mf/-l-deep/memory/MEMORY.md" "$mf/-l-deep/memory/.git/inside.md"
old "$mf/-l-deep/memory/MEMORY.md"
# Other projects folders: one named by an absolute path, one by ~/, one by a relative path that
# starts with a dash.
mkdir -p "$mf_dir/-rel/$A/memory"
touch "$mf_dir/alt/-alt-one/memory/MEMORY.md" "$mf_dir/home/alt2/-alt-two/memory/MEMORY.md" \
  "$mf_dir/-rel/$A/memory/MEMORY.md"
mf_cwd "$mf_dir/-rel/$A" t1 "$mf_dir/live"

# -busy: 2,000 fresh transcripts, more names than one write to a pipe holds, so find is still
# writing them after a reader that stopped at the first has gone.
mkdir -p "$mf/-busy/memory"; touch "$mf/-busy/memory/MEMORY.md"
( cd "$mf/-busy" &&
  awk 'BEGIN { for (i = 1; i <= 2000; i++) print "a-recent-session-transcript-" i ".jsonl" }' |
    xargs touch )

mf_run() { HOME="$mf_dir/home" sh ./memory-folders.sh "$@" </dev/null; }
# root/lock can't be read for these two runs only, so a suite stopped later leaves nothing that
# can't be removed.
chmod 000 "$mf_dir/root/lock"
mf_out=$(mf_run '' "$mf_dir/root" 2>&1); mf_rc=$?
mf_err=$(mf_run '' "$mf_dir/root" 2>&1 >/dev/null)
mf_locked=yes; ls "$mf_dir/root/lock" >/dev/null 2>&1 && mf_locked=no   # root reads it anyway
chmod 755 "$mf_dir/root/lock"
# With SIGPIPE ignored, as a CI runner leaves it, a write to a pipe whose reader has gone is an
# error and not a quiet end.
mf_pipe=$( (trap '' PIPE; mf_run '' "$mf_dir/root") 2>&1 >/dev/null )
blk() { printf '%s\n' "$mf_out" | sed -n "/^== $1\$/,/^\$/p"; }   # one folder's lines
mfc() { # has|lacks output text label
  case "$2" in *"$3"*) found=has ;; *) found=lacks ;; esac
  if [ "$found" = "$1" ]; then echo "ok   memory-folders.sh  $4"
  else echo "FAIL memory-folders.sh  $4: output $found '$3'"; fail=1; fi
}
[ "$mf_rc" = 0 ] && echo "ok   memory-folders.sh  exits 0" || { echo "FAIL memory-folders.sh  exits 0: got $mf_rc"; fail=1; }
[ -z "$mf_err" ] && echo "ok   memory-folders.sh  prints nothing on standard error" ||
  { echo "FAIL memory-folders.sh  prints nothing on standard error: $mf_err"; fail=1; }
[ -z "$mf_pipe" ] && echo "ok   memory-folders.sh  prints nothing on standard error with SIGPIPE ignored" ||
  { echo "FAIL memory-folders.sh  prints nothing on standard error with SIGPIPE ignored: $mf_pipe"; fail=1; }
mfc has   "$(blk "$A")" "project: $mf_dir/live (exists; from a session transcript)" 'a path from a transcript, past a line with no cwd'
mfc lacks "$(blk "$A")" 'second-cwd-in-the-file'                    'reads only the first cwd in a transcript'
mfc has   "$(blk "$A")" 'notes: 19, index lines: 7, git repository: yes, changed in the last 30 days: yes' 'counts notes and index lines, without the index as a note'
mfc has   "$(blk "$A")" '     -n starts with a dash, holds a back\slash and %s' 'prints an index line as written'
mfc has   "$(blk "$A")" '   index:
     - [One](one.md)'                                               'heads the index lines'
mfc has   "$(blk "$A")" '   not in the index: 2.md, b.md, c.md, d.md, ne.md, o.e.md, rep.md, testing.md, two.md' 'the notes the index does not name: fixed text, and not the tail of a longer name'
mfc lacks "$(blk "$A" | grep 'not in the index')" 'dash'            'a named note with a leading dash is not listed'
mfc lacks "$(blk "$A" | grep 'not in the index')" 'bare'            'a note named at the start of an index line is not listed'
mfc lacks "$(blk "$A" | grep 'not in the index')" 'later'           'a note named the second time a line holds its name is not listed'
mfc lacks "$(blk "$A" | grep 'not in the index')" 'q\n'             'a named note with a backslash in its name is not listed'
mfc has   "$(blk "$B")" "project: $mf_dir/nowhere (gone; from a session transcript)" 'a path that is gone'
mfc has   "$(blk "$B")" 'notes: 0, index lines: 1, git repository: no, changed in the last 30 days: no' 'nothing changed in 30 days, a file of another kind aside'
mfc lacks "$(blk "$B")" 'not in the index'                          'no line when every note is named'
mfc has   "$(blk "$C")" "project: $mf_dir/live2 (exists; from a session transcript)" 'drops a worktree tail, and reads a cwd with spaces round the colon'
mfc has   "$(blk "$D")" "project: $mf_dir/pre/fer (exists; from a session transcript)" 'a path that exists wins over a newer one that is gone'
mfc has   "$(blk "$D")" 'changed in the last 30 days: yes'          'a fresh transcript counts as a change'
mfc has   "$(blk "$E")" "project: $mf_dir/fi-ve (gone; from a session transcript)" 'reads the five newest transcripts only'
mfc has   "$(blk "$M")" "project: $mf_dir/tw-o (exists;"            'of two paths that exist, the newest transcript wins'
mfc has   "$(blk "$N")" "project: $mf_dir/go-ne (gone;"             'of two paths that are gone, the newest transcript wins'
mfc has   "$(blk "$SP")" "project: $mf_dir/sp ace (exists; from a session transcript)" 'a path with a space, from a transcript'
mfc has   "$(blk "$LG")" "project: $mf_long (exists; from a session transcript)" 'a name past 200 characters matches the start of its path'
mfc has   "$(blk "$LG")" 'changed in the last 30 days: yes'         'a long name counts a worktree session, in a folder that shares its first 200 characters'
mfc has   "$(blk "$LG2")" 'project: no folder matches the folder name' 'a long name skips a transcript whose path does not start as the name does'
mfc has   "$(blk "$EX")" 'project: no folder matches the folder name' 'a name of 200 characters is matched whole'
mfc has   "$(blk -x-other)" "project: $mf_dir/root/x/other (exists; from the folder name)" 'skips a transcript that began in another folder'
mfc has   "$(blk C--Users-x)" 'project: unknown'                    'skips a cwd holding a backslash'
mfc has   "$(blk -usr-bin)" "project: $mf_dir/root/usr/bin (exists; from the folder name)" 'a path from the folder name, under the root'
mfc has   "$(blk -usr-bin)" 'notes: 2, index lines: none, git repository: no, changed in the last 30 days: yes' 'notes and no index; a fresh note counts as a change, one in a subfolder is not a note'
mfc has   "$(blk -usr-bin)" 'not in the index: a.md, b.md'          'with no index, every note is listed'
mfc lacks "$(blk -usr-bin)" '   index:'                             'no index heading without an index'
mfc has   "$(blk -my-app--hidden-x-y)" "project: $mf_dir/root/my-app/.hidden/x y (exists; from the folder name)" 'a name spelt by a path with a hyphen, a dot and a space'
mfc has   "$(blk -am-b)" "project: $mf_dir/root/am/b (exists; from the folder name)" 'of two paths that spell a name, the first found'
mfc has   "$(blk -fi-le)" 'project: no folder matches the folder name' 'a file that spells the name is no project'
mfc has   "$(blk -f-unknown-x)" 'project: no folder matches the folder name' 'a name no folder spells, with a transcript that has no cwd'
mfc has   "$(blk ---dotx)" 'project: no folder matches the folder name' 'does not read "." as part of a path'
mfc has   "$(blk ----up)" 'project: no folder matches the folder name' 'does not climb above the root through ".."'
mfc has   "$(blk -zz-b-c)" 'project: no folder matches the folder name' 'a name is spelt from its first letter'
mfc has   "$(blk -e-f-g-h)" "project: $mf_dir/root/e/f/g/h (exists; from the folder name)" 'of four paths that spell a name, the first found'
mfc has   "$(blk -pq-r)" 'project: no folder matches the folder name' 'a path part is spelt whole'
mfc has   "$(blk -gone-b-)" 'project: no folder matches the folder name' 'a name ending in a dash is not spelt by a path without it'
mfc has   "$(blk -proj-a-)" "project: $mf_dir/root/proj/a_ (exists; from the folder name)" 'a name ending in a dash is spelt by a path that ends in such a character'
mfc has   "$(blk -tr--x)" "project: $mf_dir/root/tr /x (exists; from the folder name)" 'a path part that ends in a space'
# Root reads a folder whatever its mode, so the case is left out when the folder could be listed.
[ "$mf_locked" = no ] ||
  mfc has "$(blk -lock-in)" 'project: no folder matches the folder name' 'a folder that cannot be read spells nothing'
mfc has   "$(blk tests)" 'project: unknown'                         'a name with no leading dash spells no path'
mfc has   "$(blk tests)" 'changed in the last 30 days: no'          'with no path, a folder beside it counts for nothing'
mfc has   "$(blk "$S")" 'changed in the last 30 days: yes'          'a session in a worktree of the project counts as a change'
mfc has   "$(blk "$U")" 'changed in the last 30 days: yes'          'a session in a subfolder counts as a change, going by its newest transcript, though it has an empty memory folder'
mfc has   "$(blk "$V")" 'changed in the last 30 days: no'           'a session in another project whose path starts the same does not'
mfc has   "$(blk "$P")" 'changed in the last 30 days: no'           'a subfolder with a note of its own is another project'
mfc has   "$(blk "$G")" 'changed in the last 30 days: yes'          'a project path is matched as text, not as a pattern'
mfc has   "$(blk -age-old)" 'changed in the last 30 days: no'       'a change 45 days ago is not in the last 30'
mfc has   "$(blk -age-new)" 'changed in the last 30 days: yes'      'a change 20 days ago is'
mfc lacks "$mf_out" '== -h-empty'                                   'an empty memory folder is not listed'
mfc lacks "$mf_out" '== -j-other'                                   'a memory folder with no Markdown is not listed'
mfc lacks "$mf_out" '== -i-nomem'                                   'a project with no memory folder is not listed'
mfc has   "$mf_out" 'Memory folders with an index or a note: 39. Empty ones, not listed: 3.' 'the closing counts'
mfc has   "$(blk -k-long)" '     - line 200 of the index'           'prints the first 200 index lines'
mfc lacks "$(blk -k-long)" 'line 201 of'                            'stops after 200 index lines'
mfc has   "$(blk -k-long)" '     (3 more lines not shown)'          'says how many index lines it left out'
mfc has   "$(blk -k-long)" 'index lines: 203,'                      'counts every index line'
mfc has   "$(blk -l-deep)" 'git repository: yes, changed in the last 30 days: no' 'a change below the memory folder does not count'
mfc has   "$(mf_run '' "$mf_dir/root/" 2>&1)" "project: $mf_dir/root/usr/bin (exists;" 'a root named with a trailing slash'
mf_alt=$(mf_run "$mf_dir/alt" "$mf_dir/root" 2>&1)
mfc has   "$mf_alt" '== -alt-one'                                   'reads the folder its argument names'
mfc lacks "$mf_alt" "== $A"                                         'with an argument, leaves the default folder'
mfc has   "$(mf_run '~/alt2' "$mf_dir/root" 2>&1)" '== -alt-two'    'a quoted ~/ argument'
mf_rel=$(cd "$mf_dir" && HOME="$mf_dir/home" sh "$OLDPWD/memory-folders.sh" -rel "$mf_dir/root" 2>&1 </dev/null)
mfc has   "$mf_rel" "== $A"                                         'a relative argument that starts with a dash'
mfc has   "$mf_rel" "project: $mf_dir/live (exists;"                'reads transcripts under a relative argument'
mfc has   "$mf_rel" 'changed in the last 30 days: yes'              'finds changes under a relative argument'
mfc has   "$(mf_run "$mf_dir/empty-home" "$mf_dir/root" 2>&1)" 'Memory folders with an index or a note: 0. Empty ones, not listed: 0.' 'a projects folder with nothing in it'
mf_none=$(HOME="$mf_dir/no-projects" sh ./memory-folders.sh '' "$mf_dir/root" 2>&1 </dev/null); mf_none_rc=$?
mfc has   "$mf_none" "No projects folder, nothing to list: $mf_dir/no-projects/.claude/projects" 'says so when there is no projects folder'
[ "$mf_none_rc" = 0 ] && echo "ok   memory-folders.sh  exits 0 with no projects folder" ||
  { echo "FAIL memory-folders.sh  exits 0 with no projects folder: got $mf_none_rc"; fail=1; }
[ "$mf_none" = "No projects folder, nothing to list: $mf_dir/no-projects/.claude/projects" ] &&
  echo "ok   memory-folders.sh  stops there with no projects folder" ||
  { echo "FAIL memory-folders.sh  stops there with no projects folder: got '$mf_none'"; fail=1; }
rm -rf "$mf_dir"
fi
# mutate.py: added_in, which gives the new-side numbers of the lines a diff of one file adds, so
# that --added knows which to delete. Each row is the numbers, a label and the diff's lines. The
# diff is read as bytes, as added_lines reads git's, so a carriage return stays one; -B leaves no
# __pycache__ beside mutate.py.
if want mutate.py; then
adds() { # expected label diff-line...
  local want=$1 label=$2 got; shift 2
  got=$(printf '%s\n' "$@" | python3 -B -c 'import sys; sys.path.insert(0, "tests"); import mutate
print(mutate.added_in(sys.stdin.buffer.read().decode()))')
  if [ "$got" = "$want" ]; then echo "ok   mutate.py  added_in: $label"
  else echo "FAIL mutate.py  added_in: $label: want $want, got $got"; fail=1; fi
}
if python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>/dev/null; then
head=('diff --git a/f b/f' '--- a/f' '+++ b/f')
adds '[2, 6]' 'no context, as -U0 prints' "${head[@]}" \
  '@@ -1,0 +2 @@ a' '+X' '@@ -4,0 +6 @@ d' '+Y'
adds '[2, 6]' 'three lines of context' "${head[@]}" \
  '@@ -1,6 +1,8 @@' ' a' '+X' ' b' ' c' ' d' '+Y' ' e' ' f'
adds '[3, 4]' 'deletions, then additions, one shaped like a hunk header' "${head[@]}" \
  '@@ -2,2 +1,0 @@' '-b' '-c' '@@ -5 +3,2 @@ x' '-e' '+E' '+@@ -1 +1 @@' '\ No newline at end of file'
adds '[1, 2]' 'the no-newline marker before the added lines is not one of them' "${head[@]}" \
  '@@ -1 +1,2 @@' '-a' '\ No newline at end of file' '+a' '+b'
adds '[3]' 'a blank context line printed bare' "${head[@]}" \
  '@@ -1,3 +1,4 @@' ' a' '' '+X' ' c'
adds '[2]' 'a carriage return does not end a line' "${head[@]}" \
  '@@ -1,0 +2 @@' $'+a\r@@ -9 +10,3 @@ z'
adds '[1, 2]' 'a second file header, as for a symlink that became a file' "${head[@]}" \
  '@@ -1 +0,0 @@' '-target' 'diff --git a/f b/f' '--- /dev/null' '+++ b/f' \
  '@@ -0,0 +1,2 @@' '+echo a' '+echo b'
# mutations.edits: each case gives a script and, for every edit it should get, the line that
# edit leaves, leading blanks cut. The order of the expected lines doesn't matter; their number does.
changes() { # label sh|awk script changed-line...
  local label=$1 got; shift
  got=$(python3 -B -c 'import re, sys; sys.path.insert(0, "tests"); import mutations
mode, text, *want = sys.argv[1:]
try:
    got = [(text[:e.start] + e.new + text[e.end:]).split("\n")[text.count("\n", 0, e.start)].lstrip()
           for e in mutations.edits(text, mode == "awk")]
except mutations.ScanError as e:
    m = re.match(r"line \d+: ", str(e))
    got = ["ScanError " + (m[0] if m else str(e))]
if sorted(got) != sorted(want):
    print(f"want {sorted(want)}, got {sorted(got)}")' "$@" 2>&1) || got=${got:-python3 failed}
  if [ -z "$got" ]; then echo "ok   mutate.py  edits: $label"
  else echo "FAIL mutate.py  edits: $label: $got"; fail=1; fi
}
# Code after the text a case expects nothing from: it gets these two edits only if it is read.
tail_code='a=1; b=2'
read_on=(':; b=2' 'a=1; :')

changes 'case: two alternatives, each dropped, and loosened at front and back' sh \
  'case $f in a|b) ;; esac' \
  'case $f in b) ;; esac' 'case $f in a) ;; esac' \
  'case $f in *a|b) ;; esac' 'case $f in a*|b) ;; esac' \
  'case $f in a|*b) ;; esac' 'case $f in a|b*) ;; esac'
changes 'case: spaced alternatives on an arm of their own line' sh \
  $'case $1 in\n  -a | -b) shift ;;\nesac' \
  '-b) shift ;;' '-a) shift ;;' '*-a | -b) shift ;;' '-a* | -b) shift ;;' \
  '-a | *-b) shift ;;' '-a | -b*) shift ;;'
changes 'case: the literal beside a removed * goes, and a lone alternative stays' sh \
  $'case $f in\n  *_test.go) ;;\n  *_test.py) ;;\n  */tests/*) ;;\nesac' \
  '*test.go) ;;' '*_test.go*) ;;' '*test.py) ;;' '*_test.py*) ;;' '*tests/*) ;;' '*/tests*) ;;'
changes 'case: each [...] opened to *, one at a time' sh \
  $'case $f in\n  *.test.[jt]s) ;;\n  [ab]-[cd]) ;;\nesac' \
  '*test.[jt]s) ;;' '*.test.[jt]s*) ;;' '*.test.*s) ;;' \
  '*[ab]-[cd]) ;;' '[ab]-[cd]*) ;;' '*-[cd]) ;;' '[ab]-*) ;;'
changes 'case: a bare * arm gives nothing, and "" becomes *' sh \
  $'case $f in\n  "") ;;\n  *) ;;\nesac' '*) ;;'
changes 'case: an optional leading (, and a quoted part of a pattern' sh \
  $'case $f in\n  (ab) ;;\n  "$ROOT"/*) ;;\nesac' \
  '(*ab) ;;' '(ab*) ;;' '*"$ROOT"/*) ;;' '"$ROOT"*) ;;'
changes 'case: inside $(...)' sh \
  'x=$(case $1 in ab) echo y ;; esac)' \
  'x=$(case $1 in *ab) echo y ;; esac)' 'x=$(case $1 in ab*) echo y ;; esac)'
changes 'case: */* gives its one looser form once' sh $'case $f in\n  */*) ;;\nesac' '**) ;;'

changes 'awk regex: ^ and $ each dropped, or the last [...] where there is no $' awk \
  $'/^ab$/ { next }\n/x[0-9]y[a-z]/ { next }\n/c[0-9]$/ { next }' \
  '/ab$/ { next }' '/^ab/ { next }' '/x[0-9]y/ { next }' '/c[0-9]/ { next }'
changes 'awk regex: [:space:] narrowed, alone and in a larger class' awk \
  $'/a[[:space:]]b/ { next }\n/c[[:space:];]d/ { next }' '/a[ ]b/ { next }' '/c[ ;]d/ { next }'
changes 'awk regex: a + dropped, each alternative on its own' awk \
  $'/ab+c/ { next }\n/^d|^e/ { next }' '/abc/ { next }' '/d|^e/ { next }' '/^d|e/ { next }'
changes 'awk regex: an escaped $ or + and a + in a class are left' awk \
  $'/a\\$/ { next }\n/b\\+c/ { next }\n/[+]d/ { next }'
changes 'awk regex: a division is not one' awk '{ x = a / b / c; }'
changes 'awk regex: ; } and / in a class end nothing' awk \
  '/[;}/]a+/ { n = 1 }' '/[;}/]a/ { n = 1 }'
changes 'awk regex: inside an if (...)' awk \
  '{ if ($0 ~ /^x/) n = 1 }' '{ if ($0 ~ /x/) n = 1 }'

changes 'grep: anchors in either quote, and after a pipe' sh \
  $'grep -q \'^ab$\' f\necho x | grep "^cd"' \
  "grep -q 'ab$' f" "grep -q '^ab' f" 'echo x | grep "cd"'
changes 'grep -F is skipped, and + is plain without -E' sh \
  $'grep -qF \'^a+$\' f\ngrep \'b+\' f\nsed \'s/c+//\' f'
changes 'grep -E, egrep and sed -E drop a +' sh \
  $'grep -E \'a+\' f\negrep \'b+\' f\nsed -E \'s/c+//\' f' \
  "grep -E 'a' f" "egrep 'b' f" "sed -E 's/c//' f"
changes 'sed: s with any delimiter, and an address' sh \
  $'sed \'s|^x||\' f\nsed \'s#y$##\' f\nsed -n \'/^z/d\' f' \
  "sed 's|x||' f" "sed 's#y##' f" "sed -n '/z/d' f"
changes 'sed: each s command and address of a script' sh \
  $'sed \'s/ /, /g; s/^,//\' f\nsed -n \'2,/^z/p; \\|y$|d\' f\nsed \'y/^/x/; s/[/]a$/^/\' f' \
  "sed 's/ /, /g; s/,//' f" "sed -n '2,/z/p; \\|y\$|d' f" "sed -n '2,/^z/p; \\|y|d' f" \
  "sed 'y/^/x/; s/[/]a/^/' f"
changes 'sed: a label or a branch ends at a ; and text at its line' sh \
  $'sed \':a;s/^b//;ta\' f\nsed \'/c/b;s/^d//\' f\nsed \'i e;s/^f//\' f' \
  "sed ':a;s/b//;ta' f" "sed '/c/b;s/d//' f"
changes 'grep and sed: the pattern of each -e' sh \
  $'sed -e \'s/^a//\' -e \'s/b$//\' f\ngrep -e \'^a\' -qe "^b" f' \
  "sed -e 's/a//' -e 's/b\$//' f" "sed -e 's/^a//' -e 's/b//' f" \
  $'grep -e \'a\' -qe "^b" f' $'grep -e \'^a\' -qe "b" f'
changes "grep and sed: an option's quoted value is not the pattern" sh \
  $'grep -m "$n" \'^a\' f\nsed -i \'\' \'s/^b//\' f\ngrep --include \'*.md\' \'^c\' .' \
  $'grep -m "$n" \'a\' f' $'sed -i \'\' \'s/b//\' f' $'grep --include \'*.md\' \'c\' .'

changes 'statement: three on a line give three' sh 'a=0; b=0; c=0' \
  ':; b=0; c=0' 'a=0; :; c=0' 'a=0; b=0; :'
changes 'statement: those in a { } group after ||' sh 'x || { first=1; asked=2; }' \
  'x || { :; asked=2; }' 'x || { first=1; :; }'
changes 'statement: alone on its line, none' sh $'a=0\n  echo hi\nif x; then\n  b=1\nfi'
changes 'statement: an if or while condition is not deleted' sh \
  $'if x; y; then a=1; b=2; fi\nwhile read r; do c=3; d=4; done' \
  'if x; y; then :; b=2; fi' 'if x; y; then a=1; :; fi' \
  'while read r; do :; d=4; done' 'while read r; do c=3; :; done'
changes 'statement: a trailing comment is no part of it' sh 'a=0; b=1 # note; c=2' \
  ':; b=1 # note; c=2' 'a=0; : # note; c=2'
changes 'statement: a $(...) in it does not hide it' sh 'x=$(cat f; echo y); z=1' \
  ':; z=1' 'x=$(cat f; echo y); :'
changes 'statement: after the end of one that began on an earlier line' sh \
  $'while a; do\n  b\ndone; n=0\nx=$(c \\\n  d); m=0' 'done; :' 'd); :'
changes 'statement: after the start of one that goes on to a later line' sh \
  $'if a; then b=1\nelse\n  c\nfi\nf() { d=2\n  e\n}' 'if a; then :' 'f() { :'
changes 'statement: on the first and last line of a case arm that takes several' sh \
  $'case $x in\n  "") b=1\n    c\n    d ;;\nesac' '*) b=1' '"") :' ': ;;'
changes 'statement: in awk, on the first and last line of a block that takes several' awk \
  $'{ a = 1\n  b = 1\n  c = 1 }' '{ length()' 'length() }'
changes 'statement: in awk, where an else on the next line needs its if' awk \
  $'{\n  if (a) b++\n  else c++\n  if (a) { b++ }\n  else c++\n}' 'if (a) length()'
changes 'statement: in awk inside a shell script, after one that takes several lines' sh \
  $'awk \'{ a = f(1,\n  2); b = 3 }\' f' '2); length() }'"'"' f'
changes 'statement: in awk, after the end of a block that began on an earlier line' awk \
  $'{ if (a) {\n  b = 1\n} c = 1 }' '} length() }'
changes 'statement: in an awk program on one line' sh "awk '{ a = 1; b = 2 }' f" \
  "awk '{ length(); b = 2 }' f" "awk '{ a = 1; length() }' f"
changes 'statement and regex: in an awk program over several lines' sh \
  $'awk -v n="$n" \'\n  /^x/ { a = 1; b = 2 }\n\' f' \
  '/x/ { a = 1; b = 2 }' '/^x/ { length(); b = 2 }' '/^x/ { a = 1; length() }'
changes 'statement and regex: in an awk program inside $(...)' sh \
  "out=\$(awk '/^x/ { a = 1; b = 2 }' f)" \
  "out=\$(awk '/x/ { a = 1; b = 2 }' f)" "out=\$(awk '/^x/ { length(); b = 2 }' f)" \
  "out=\$(awk '/^x/ { a = 1; length() }' f)"
changes 'statement: both branches of an awk if and else' awk '{ if (x) a = 1; else b = 2 }' \
  '{ if (x) length(); else b = 2 }' '{ if (x) a = 1; else length() }'

changes 'reading: here-documents, unquoted, quoted and <<- with a tabbed end' sh \
  $'cat <<EOF\ncase x in a|b) ;; esac; grep \'^a\' f\nit\'s\nEOF\ncat <<\'END\'\nc=1; d=2 "\nEND\ncat <<-TAB\n\tit\'s; c=1; d=2\n\tTAB\n'"$tail_code" \
  "${read_on[@]}"
changes 'reading: comments with apostrophes' sh \
  $'# don\'t; c=1; d=2\n'"$tail_code # it's; e=3" 'a=1; : # it'\''s; e=3' ':; b=2 # it'\''s; e=3'
changes "reading: \$'...' with an escaped quote" sh \
  $'x=$\'it\\\'s; c=1; d=2\'\n'"$tail_code" "${read_on[@]}"
changes 'reading: a # inside a word or a ${...}' sh 'echo a#b; c=${x#y}; d=${#x}' \
  ':; c=${x#y}; d=${#x}' 'echo a#b; :; d=${#x}' 'echo a#b; c=${x#y}; :'
changes 'reading: bash arrays, on one line and several' sh \
  $'p=(one \'two;\' three)\nq=(\n  x # don\'t\n  y\n)\n'"$tail_code" "${read_on[@]}"
changes 'reading: function definitions' sh $'f() { c=1; d=2; }\ng() {\n  return 0\n}' \
  'f() { :; d=2; }' 'f() { c=1; :; }'
changes 'reading: ;; arms with no command' sh $'case $1 in\n  ab) ;;\n  *) ;;\nesac\n'"$tail_code" \
  '*ab) ;;' 'ab*) ;;' "${read_on[@]}"

changes 'an unclosed quote raises ScanError with its line' sh $'a=1\nb=\'x\nc=2' \
  'ScanError line 2: '
changes 'an unclosed quote in an awk program raises ScanError with its line' awk \
  $'{ a = 1 }\n{ b = "x }' 'ScanError line 2: '
changes 'an awk script that ends inside a block raises ScanError' awk '{ if (a) b; else' \
  'ScanError line 1: '

# What stands in for an awk statement has to run wherever a statement can: awk refuses "{}" before
# "; else", and macOS's awk stops when it reaches a bare 0.
got=$(python3 -B -c 'import subprocess, sys; sys.path.insert(0, "tests"); import mutations
program = "{ if (NR > 1) a = 1; else b = 2; if (NR) c = 3; for (;;) { d = 4; break }; e = 5 }"
found = [e for e in mutations.edits(program, awk=True) if e.label.endswith(" deleted") and e.label != "break deleted"]
if len(found) != 5:
    print(f"want 5 edits, got {[e.label for e in found]}")
for e in found:
    text = program[:e.start] + e.new + program[e.end:]
    ran = subprocess.run(["awk", text], input="1\n2\n", capture_output=True, text=True)
    if ran.returncode or ran.stderr:
        print(f"{text}: exit {ran.returncode} {ran.stderr}")' 2>&1) || got=${got:-python3 failed}
if [ -z "$got" ]; then echo "ok   mutate.py  edits: what replaces an awk statement runs"
else echo "FAIL mutate.py  edits: what replaces an awk statement runs: $got"; fail=1; fi

got=$(python3 -B -c 'import subprocess, sys; sys.path.insert(0, "tests"); import mutations
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
def parses(text):
    return subprocess.run(["bash", "-n"], input=text.encode(), capture_output=True).returncode == 0
jobs = []
for name in [*sorted(Path(".").glob("*.sh")), Path("../skills/scaffold/templates/commit-msg")]:
    text = name.read_text()
    found = mutations.edits(text)
    if not found or not parses(text):
        print(f"{name}: {len(found)} edits, original parses: {parses(text)}")
    jobs += [(f"{name}:{text.count(chr(10), 0, e.start) + 1}: {e.label}",
              text[:e.start] + e.new + text[e.end:]) for e in found]
with ThreadPoolExecutor(8) as pool:
    for (label, _), good in zip(jobs, pool.map(lambda j: parses(j[1]), jobs)):
        if not good:
            print(label)' 2>&1) || got=${got:-python3 failed}
if [ -z "$got" ]; then echo "ok   mutate.py  edits: every edit of every plugin script parses"
else echo "FAIL mutate.py  edits: every edit of every plugin script parses: $got"; fail=1; fi

# added_mutants: the expected lines are "<n> <mutant's text, / for newline>", in order, then
# whether it said the script couldn't be read. One that no longer parses has a "!" after its number.
mutants() { # label sh|awk numbers script expected...
  local label=$1 got; shift
  got=$(python3 -B -c 'import sys; sys.path.insert(0, "tests"); import mutate
mode, numbers, text, *want = sys.argv[1:]
found, unread = mutate.added_mutants(text, [int(n) for n in numbers.split()], mode == "awk")
got = [f"{m.n}{str() if m.parses else chr(33)} " + m.text.replace("\n", "/") for m in found] + ["unread" if unread else "read"]
if got != want:
    print(f"want {want}, got {got}")' "$@" 2>&1) || got=${got:-python3 failed}
  if [ -z "$got" ]; then echo "ok   mutate.py  added_mutants: $label"
  else echo "FAIL mutate.py  added_mutants: $label: $got"; fail=1; fi
}
mutants 'the deletion, then the changes inside the line, numbered from 1' sh '2 3' \
  $'#!/bin/bash\na=1; b=2\nc=3; d=4\n' \
  '1 #!/bin/bash/c=3; d=4/' '2 #!/bin/bash/:; b=2/c=3; d=4/' '3 #!/bin/bash/a=1; :/c=3; d=4/' \
  '4 #!/bin/bash/a=1; b=2/' '5 #!/bin/bash/a=1; b=2/:; d=4/' '6 #!/bin/bash/a=1; b=2/c=3; :/' read
mutants 'nothing for a line not numbered, blank or a comment' sh '1 2 3 5' \
  $'#!/bin/bash\n  # c=1; d=2\n\na=1; b=2\necho\n' \
  '1 #!/bin/bash/  # c=1; d=2//a=1; b=2/' read
mutants 'deletions only, and why, for a script that cannot be read' sh '2' \
  $'#!/bin/bash\na=1; b=2\nc=\'x\n' \
  "1 #!/bin/bash/c='x/" unread
mutants 'an awk script is read as awk' awk '1' $'{ a = 1; b = 2 }\n' \
  '1 ' '2 { length(); b = 2 }/' '3 { a = 1; length() }/' read
mutants 'a change that leaves the script unparseable is marked' sh '2' \
  $'#!/bin/bash\ncat <<A; b=1\nit is (x\nA\n' \
  '1! #!/bin/bash/it is (x/A/' '2! #!/bin/bash/:; b=1/it is (x/A/' \
  '3 #!/bin/bash/cat <<A; :/it is (x/A/' read
mutants 'an alternative on a continued line belongs to that line' sh '4' \
  $'#!/bin/bash\ncase $1 in\n  a | \\\n  b) ;;\nesac\n' \
  '1! #!/bin/bash/case $1 in/  a | \/esac/' '2 #!/bin/bash/case $1 in/  a) ;;/esac/' \
  '3 #!/bin/bash/case $1 in/  a | \/  *b) ;;/esac/' '4 #!/bin/bash/case $1 in/  a | \/  b*) ;;/esac/' read
mutants 'a deletion that leaves an awk script unparseable is marked' awk '2' \
  $'{\nif (a) b\nelse c\n}\n' \
  '1! {/else c/}/' '2 {/if (a) length()/else c/}/' read
mutants 'so is one inside an awk program a shell script quotes' sh '3' \
  $'#!/bin/bash\nawk \'{\nif (a) b\nelse c\n}\'\n' \
  "1! #!/bin/bash/awk '{/else c/}'/" "2 #!/bin/bash/awk '{/if (a) length()/else c/}'/" read
# The changes are given here: awks differ on which regexes they refuse, but none parses an open "(".
got=$(python3 -B -c 'import sys; sys.path.insert(0, "tests"); import mutate, mutations
mutations.edits = lambda text, awk: [mutations.Edit(2, 3, new, new) for new in ("(", "b")]
found, _ = mutate.added_mutants("{ a }\n", [1], True)
got = [(m.text, m.parses) for m in found]
if got != [("", True), ("{ ( }\n", False), ("{ b }\n", True)]:
    print(f"got {got}")' 2>&1) || got=${got:-python3 failed}
if [ -z "$got" ]; then echo "ok   mutate.py  added_mutants: and a change inside a line that leaves awk unable to parse it"
else echo "FAIL mutate.py  added_mutants: and a change inside a line that leaves awk unable to parse it: $got"; fail=1; fi
mutants 'no mark for an awk program that does not parse unchanged' awk '3' \
  $'{\na = = 1\nb = 2\n}\n' '1 {/a = = 1/}/' read
mutants "no mark for an awk script's first or last line where the rest parses" awk '1 3' \
  $'a\nb\nc\n' '1 b/c/' '2 a/b/' read
# The apostrophe in each comment closes the quote a deletion leaves open, so the shell still parses.
mutants "a deletion that takes one of an awk program's quotes is marked, a line between two isn't" \
  sh '2 3 5 6 7' $'#!/bin/bash\nawk \'{ a }\n\' f\n# it\'s\nb=1\nawk \'\nc\' f\n# it\'s\n' \
  "1! #!/bin/bash/' f/# it's/b=1/awk '/c' f/# it's/" "2! #!/bin/bash/awk '{ a }/# it's/b=1/awk '/c' f/# it's/" \
  "3 #!/bin/bash/awk '{ a }/' f/# it's/awk '/c' f/# it's/" "4! #!/bin/bash/awk '{ a }/' f/# it's/b=1/c' f/# it's/" \
  "5! #!/bin/bash/awk '{ a }/' f/# it's/b=1/awk '/# it's/" read
mutants 'one that joins two awk programs is marked only where the result does not parse' sh '3 6' \
  $'#!/bin/bash\nawk \'{ a\n}\' f | awk \'{\nb }\'\nawk \'{ if (a) {\n} }\' f | awk \'{\nb }\'\n' \
  "1 #!/bin/bash/awk '{ a/b }'/awk '{ if (a) {/} }' f | awk '{/b }'/" \
  "2! #!/bin/bash/awk '{ a/}' f | awk '{/b }'/awk '{ if (a) {/b }'/" read
aw_dir=$(scratch)
got=$(python3 -B -c 'import sys; sys.path.insert(0, "tests"); import mutate
found, _ = mutate.added_mutants(sys.argv[1], [1, 2], True)
if not found or not all(m.parses for m in found):
    print(f"got {found}")' "BEGIN { printf \"\" > \"$aw_dir/ran\" }
END { printf \"\" > \"$aw_dir/ran\" }
" 2>&1) || got=${got:-python3 failed}
[ -e "$aw_dir/ran" ] && got="$got the program ran"
if [ -z "$got" ]; then echo "ok   mutate.py  added_mutants: checking an awk program does not run it"
else echo "FAIL mutate.py  added_mutants: checking an awk program does not run it: $got"; fail=1; fi
rm -rf "$aw_dir"

# With GIT_DIR and GIT_INDEX_FILE exported, as git does for a hook or an alias in a linked
# worktree, the copy's git commands and the suites must still leave that repository alone.
mr_dir=$(scratch)
mkdir -p "$mr_dir/real/plugin"; echo a > "$mr_dir/real/a"
git -C "$mr_dir/real" init -q && git -C "$mr_dir/real" add a
mr_state() { git -C "$mr_dir/real" config core.bare; git -C "$mr_dir/real" ls-files -s; }
mr_before=$(mr_state); echo b > "$mr_dir/real/b"
got=$(GIT_DIR=$mr_dir/real/.git GIT_INDEX_FILE=$mr_dir/real/.git/index \
  python3 -B -c 'import sys; sys.path.insert(0, "tests"); import mutate
from pathlib import Path
real, copy = Path(sys.argv[1]), Path(sys.argv[2])
copy.mkdir()
mutate.PLUGIN = real / "plugin"
mutate.copy_repository(copy)
listed = mutate.git(copy, "ls-files").stdout.split()
if listed != [b"a", b"b"] or not (copy / ".git").is_dir():
    print(f"the copy lists {listed}")
print(*(k for k in mutate.env_with(None) if k in ("GIT_DIR", "GIT_INDEX_FILE")), end="")' \
  "$mr_dir/real" "$mr_dir/copy" 2>&1) || got=${got:-python3 failed}
[ "$(mr_state)" = "$mr_before" ] || got="$got the repository GIT_DIR names changed"
if [ -z "$got" ]; then echo "ok   mutate.py  an exported GIT_DIR is not the copy's repository"
else echo "FAIL mutate.py  an exported GIT_DIR is not the copy's repository: $got"; fail=1; fi
rm -rf "$mr_dir"
else
  echo "skip mutate.py  added_in, edits, added_mutants: needs python3 (3.11 or later)"
fi
fi
# hooks.json: the wiring the docs describe. Each compares the whole list of entries, in every
# event, that run the script, so wiring it into a second entry or event fails too.
wired() { # script jq-expression-per-entry: [event, expression] for every entry, any event, that runs it
  jq -c --arg s "/scripts/$1" \
    "[.hooks | to_entries[] | .key as \$e | .value[] | select(any(.hooks[]; (.command // \"\") | endswith(\$s))) | [\$e, $2]]" \
    ../hooks/hooks.json
}
for g in bash-guard.sh git-guard.sh; do
  want "$g" || continue
  [ "$(wired "$g" .matcher)" = '[["PreToolUse","Bash"]]' ] && echo "ok   $g  hooks.json runs it before each Bash call" ||
    { echo "FAIL $g  hooks.json runs it before each Bash call"; fail=1; }
done
if want tests-dir-guard.sh; then
[ "$(wired tests-dir-guard.sh .matcher)" = '[["PreToolUse","Write|Edit|MultiEdit"]]' ] &&
  echo "ok   tests-dir-guard.sh  hooks.json runs it before each Write, Edit and MultiEdit" ||
  { echo "FAIL tests-dir-guard.sh  hooks.json runs it before each Write, Edit and MultiEdit"; fail=1; }
fi
# Every hook is a command under the plugin's scripts/, its root quoted so a path with a space runs.
if want hooks.json; then
jq -e '[.hooks[][] | .hooks[] | .type == "command" and ((.command // "") | startswith("\"${CLAUDE_PLUGIN_ROOT}\"/scripts/"))] | all' \
  ../hooks/hooks.json >/dev/null && echo "ok   hooks.json  every hook runs a quoted \${CLAUDE_PLUGIN_ROOT}/scripts/ command" ||
  { echo "FAIL hooks.json  every hook runs a quoted \${CLAUDE_PLUGIN_ROOT}/scripts/ command"; fail=1; }
fi
if want plan-recovery.sh; then
[ "$(wired plan-recovery.sh .matcher)" = '[["SessionStart","startup|resume|clear|compact|fork"],["PreCompact",null]]' ] &&
  echo "ok   plan-recovery.sh  hooks.json runs it at each session start and before a compaction" ||
  { echo "FAIL plan-recovery.sh  hooks.json runs it at each session start and before a compaction"; fail=1; }
fi
if want update-check.sh; then
[ "$(wired update-check.sh .matcher)" = '[["SessionStart","startup"]]' ]
uc_expect $? 'hooks.json runs it at startup only'
fi
if want check-hook.sh; then
[ "$(wired check-hook.sh '.matcher, (.hooks[] | .timeout)')" = '[["PostToolUse","Write|Edit|MultiEdit",120]]' ] &&
  echo "ok   check-hook.sh  hooks.json runs it after Write, Edit and MultiEdit, with a 120-second timeout" ||
  { echo "FAIL check-hook.sh  hooks.json runs it after Write, Edit and MultiEdit, with a 120-second timeout"; fail=1; }
fi

if [ -n "$only" ] && [ -z "$ran" ]; then
  printf 'FAIL MINNEL_GUARDS_ONLY names no script with cases here: %s\n' "$only"; exit 2
fi
exit $fail
