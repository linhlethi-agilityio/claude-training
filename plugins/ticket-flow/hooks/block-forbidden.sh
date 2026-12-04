#!/usr/bin/env bash
# PreToolUse hook (Bash) from the ticket-flow plugin: block git and test commands that
# skip checks, rewrite history, lose work or land on main without a pull request.
# Exit 2 = block the call; the message on stderr goes back to Claude.
set -euo pipefail

input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
[ -z "$cmd" ] && exit 0

block() {
  echo "Blocked by the ticket-flow plugin (hooks/block-forbidden.sh): $1" >&2
  exit 2
}

has() { grep -Eq -- "$1" <<<"$cmd"; }

S='(^|[[:space:];&|(])' # start of a word
E='([[:space:];&|)]|$)' # end of a word

branch=""
if [ -n "$cwd" ] && [ -d "$cwd" ]; then
  branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || true)
fi

has "${S}--no-verify${E}" && block "--no-verify skips the git hooks. Fix the failure instead."

PUSH="${S}git[[:space:]]+push"
has "${PUSH}[[:space:]](.*[[:space:]])?(-f|--force[^[:space:]]*|\+[^[:space:]]+)${E}" && block "never force-push."
has "${PUSH}[[:space:]]+(-[^[:space:]]+[[:space:]]+)*[^-[:space:]][^[:space:]]*[[:space:]]+([^[:space:]]+:)?(main|master)${E}" &&
  block "main changes only through a merged pull request."
has "${PUSH}${E}" && [[ "$branch" =~ ^(main|master)$ ]] &&
  block "you are on $branch; push a ticket branch instead."

TEST="${S}(jest|vitest|npx[[:space:]]+(jest|vitest)|(pnpm|npm|yarn|bun)[[:space:]]+(run[[:space:]]+)?(test|jest|vitest))"
has "${TEST}[[:space:]](.*[[:space:]])?(-u|--updateSnapshot|--update|--ci=false)${E}" &&
  block "never update snapshots to make a test pass; find the cause, and stop and ask if the snapshot itself must change."

has "${S}git[[:space:]]+add${E}.*\.env(\.[A-Za-z0-9_-]+)?${E}" && ! has '\.env\.(sample|example)' &&
  block "only the sample env file may be committed."
has "${S}git[[:space:]]+add[[:space:]](.*[[:space:]])?(-f|--force)${E}" && block "git add --force bypasses .gitignore."
has "${S}git[[:space:]]+reset[[:space:]](.*[[:space:]])?--hard${E}" &&
  block "git reset --hard throws away uncommitted work. Ask the user, or use a WIP commit."
has "${S}git[[:space:]]+clean[[:space:]](.*[[:space:]])?(-[a-zA-Z]*f[a-zA-Z]*|--force)${E}" &&
  block "git clean -f deletes untracked files for good. Ask the user first."
BR="${S}git[[:space:]]+branch[[:space:]](.*[[:space:]])?"
if has "${BR}-[a-zA-Z]*D[a-zA-Z]*${E}" ||
  { has "${BR}(-[a-zA-Z]*d[a-zA-Z]*|--delete)${E}" && has "${BR}(-[a-zA-Z]*f[a-zA-Z]*|--force)${E}"; }; then
  block "git branch -D deletes unmerged work. Use git branch -d (merged only) or ask the user."
fi
has "${S}git[[:space:]]+worktree[[:space:]]+remove[[:space:]](.*[[:space:]])?(-f|--force)${E}" &&
  block "git worktree remove --force throws away uncommitted work. Ask the user first."

if has "${S}git[[:space:]]+commit${E}" && [[ "$branch" =~ ^(main|master)$ ]]; then
  block "do not commit on $branch; create a ticket branch first."
fi

exit 0
