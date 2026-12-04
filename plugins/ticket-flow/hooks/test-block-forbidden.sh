#!/usr/bin/env bash
# Tests for block-forbidden.sh. Run: bash plugins/ticket-flow/hooks/test-block-forbidden.sh
set -uo pipefail

hook="$(cd "$(dirname "$0")" && pwd)/block-forbidden.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git -C "$tmp" init -q -b main main-repo
git -C "$tmp" init -q -b feat/x-1 feature-repo

fail=0
run() { # expected(0|2) cwd command
  local want=$1 dir=$2 cmd=$3 got
  jq -n --arg c "$cmd" --arg d "$dir" '{tool_input:{command:$c},cwd:$d}' | bash "$hook" >/dev/null 2>&1
  got=$?
  if [ "$got" != "$want" ]; then
    echo "FAIL (want $want, got $got) in $(basename "$dir"): $cmd"
    fail=1
  fi
}
F="$tmp/feature-repo"
M="$tmp/main-repo"

# Allowed
run 0 "$F" 'git push -u github feat/x-1'
run 0 "$F" 'git push origin feat/x-1'
run 0 "$F" 'git push'
run 0 "$F" 'git commit -m "fix(X-1): thing"'
run 0 "$F" 'pnpm jest src/a.test.ts'
run 0 "$F" 'pnpm test --ci'
run 0 "$F" 'git add .env.sample'
run 0 "$F" 'git add .env.example src/a.ts'
run 0 "$F" 'git branch -d feat/old'
run 0 "$F" 'git worktree remove ../wt'
run 0 "$M" 'git pull --ff-only origin main'
run 0 "$M" 'git switch -c feat/x-2'
run 0 "$F" 'git push github feat/x-1 && rm -f tmp.txt'
run 0 "$F" 'git push -u github feat/x-1 && echo 1 +2'
run 0 "$F" 'git worktree remove ../wt && rm -f x'
run 0 "$F" 'git commit -m "fix: x" && git reset HEAD~0 --soft; echo --hard'
run 0 "$M" 'git push github feat/x-1'
run 0 "$M" "git -C $F push"
run 0 "$M" "cd $F && git commit -m x"
run 0 "$F" 'git push origin feat/main-page'

# Blocked
run 2 "$F" 'git commit --no-verify -m x'
run 2 "$F" 'git push -f origin feat/x-1'
run 2 "$F" 'git push --force-with-lease origin feat/x-1'
run 2 "$F" 'git push origin +feat/x-1'
run 2 "$F" 'git push origin main'
run 2 "$F" 'git push github HEAD:main'
run 2 "$F" 'git push -u origin feat/x-1:master'
run 2 "$M" 'git push'
run 2 "$M" 'git push -u origin HEAD'
run 2 "$M" 'git commit -m x'
run 2 "$F" 'pnpm jest -u'
run 2 "$F" 'npx jest src/a.test.ts -u'
run 2 "$F" 'npm run test -- -u'
run 2 "$F" 'vitest --update'
run 2 "$F" 'pnpm test --ci=false'
run 2 "$F" 'git add .env.local'
run 2 "$F" 'git add -f dist/'
run 2 "$F" 'git reset --hard HEAD~1'
run 2 "$F" 'git clean -fd'
run 2 "$F" 'git clean --force'
run 2 "$F" 'git branch -D feat/old'
run 2 "$F" 'git branch -d -f feat/old'
run 2 "$F" 'git worktree remove --force ../wt'
run 2 "$F" 'git push origin HEAD:refs/heads/main'
run 2 "$F" 'git push origin feat/x-1 main'
run 2 "$F" 'git push --repo=github main'
run 2 "$F" 'git push --all origin'
run 2 "$F" 'git push --mirror origin'
run 2 "$M" 'git push origin HEAD'
run 2 "$F" "cd $M && git push"
run 2 "$F" "git -C $M commit -m x"
run 2 "$F" 'git add .env.sample .env.local'
run 2 "$F" 'git add config/.env.production'
run 2 "$F" 'echo ok && git push -f origin feat/x-1'
run 2 "$F" '(git push origin main)'
run 2 "$F" 'env X=1 git push -f origin feat/x-1'
run 2 "$M" 'sudo git commit -m x'
run 2 "$M" 'X=1 git commit -m x'
run 2 "$F" "bash -c 'git push origin main'"
run 2 "$M" 'git push -o ci.skip origin'
run 2 "$F" "cd $M && cd - && cd $M && git push"
run 2 "$F" 'git push origin HEAD:main)'

[ "$fail" = 0 ] && echo "block-forbidden: all cases pass"
exit "$fail"
