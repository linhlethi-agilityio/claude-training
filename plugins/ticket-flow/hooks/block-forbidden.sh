#!/usr/bin/env bash
# PreToolUse hook (Bash) from the ticket-flow plugin: block git and test commands that
# skip checks, rewrite history, lose work or land on main without a pull request.
# Exit 2 = block the call; the message on stderr goes back to Claude.
set -euo pipefail

input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
[ -z "$cmd" ] && exit 0
[ -n "$cwd" ] && [ -d "$cwd" ] || cwd=$PWD

block() {
  echo "Blocked by the ticket-flow plugin (hooks/block-forbidden.sh): $1" >&2
  exit 2
}

has() { grep -Eq -- "$1" <<<"$cmd"; }

S='(^|[[:space:];&|(])' # start of a word
E='([[:space:];&|)]|$)' # end of a word
A='([^;&|]*[[:space:]])?' # other arguments of the same command (stops at ; & |)

# --- Whole-line rules ----------------------------------------------------------

has "${S}--no-verify${E}" && block "--no-verify skips the git hooks. Fix the failure instead."

TEST="${S}(jest|vitest|npx[[:space:]]+(jest|vitest)|(pnpm|npm|yarn|bun)[[:space:]]+(run[[:space:]]+)?(test|jest|vitest))"
has "${TEST}[[:space:]]${A}(-u|--updateSnapshot|--update|--ci=false)${E}" &&
  block "never update snapshots to make a test pass; find the cause, and stop and ask if the snapshot itself must change."

has "${S}git[[:space:]]+reset[[:space:]]${A}--hard${E}" &&
  block "git reset --hard throws away uncommitted work. Ask the user, or use a WIP commit."
has "${S}git[[:space:]]+clean[[:space:]]${A}(-[a-zA-Z]*f[a-zA-Z]*|--force)${E}" &&
  block "git clean -f deletes untracked files for good. Ask the user first."
BR="${S}git[[:space:]]+branch[[:space:]]${A}"
if has "${BR}-[a-zA-Z]*D[a-zA-Z]*${E}" ||
  { has "${BR}(-[a-zA-Z]*d[a-zA-Z]*|--delete)${E}" && has "${BR}(-[a-zA-Z]*f[a-zA-Z]*|--force)${E}"; }; then
  block "git branch -D deletes unmerged work. Use git branch -d (merged only) or ask the user."
fi
has "${S}git[[:space:]]+worktree[[:space:]]+remove[[:space:]]${A}(-f|--force)${E}" &&
  block "git worktree remove --force throws away uncommitted work. Ask the user first."

# --- Per-command rules: push, commit, add -----------------------------------------
# Split on && || ; | and follow `cd <dir>` and `git -C <dir>`, so the branch checked is
# the one the command acts on. Quotes are not parsed; a quoted message that contains a
# separator is split too, which can only add blocks, never remove them.

is_main() { [[ "$1" =~ ^(refs/heads/)?(main|master)$ ]]; }

check_push() { # $1 = branch of the target repo, then the push arguments
  local br=$1 remote="" refspecs=() a dst
  shift
  for a in "$@"; do
    case "$a" in
    -f | --force | --force-with-lease* | --force-if-includes | --mirror) block "never force-push." ;;
    --all | --branches) block "--all pushes main too; push the ticket branch by name." ;;
    --repo=*) remote=${a#--repo=} ;;
    -*) ;;
    *) if [ -z "$remote" ]; then remote=$a; else refspecs+=("$a"); fi ;;
    esac
  done
  if [ ${#refspecs[@]} -eq 0 ]; then
    is_main "$br" && block "you are on $br; push a ticket branch instead."
    return 0
  fi
  for a in "${refspecs[@]}"; do
    [[ "$a" == +* ]] && block "never force-push (+refspec)."
    dst=${a#*:}
    [ "$dst" = HEAD ] || [ "$a" = HEAD ] && dst=$br
    is_main "$dst" && block "main changes only through a merged pull request."
  done
  return 0
}

check_add() {
  local a base
  for a in "$@"; do
    case "$a" in -f | --force) block "git add --force bypasses .gitignore." ;; esac
    base=${a##*/}
    if [[ "$base" =~ ^\.env(\..+)?$ ]] && ! [[ "$base" =~ ^\.env\.(sample|example)$ ]]; then
      block "only the sample env file may be committed ($a)."
    fi
  done
  return 0
}

dir=$cwd
while IFS= read -r seg; do
  read -ra t <<<"$seg" || true
  [ ${#t[@]} -eq 0 ] && continue
  if [ "${t[0]}" = cd ]; then
    nd=${t[1]:-$HOME}
    [[ "$nd" == /* ]] || nd="$dir/$nd"
    dir=$nd
    continue
  fi
  [ "${t[0]}" = git ] || continue
  gdir=$dir
  i=1
  while [ $i -lt ${#t[@]} ] && [[ "${t[$i]}" == -* ]]; do
    case "${t[$i]}" in
    -C)
      i=$((i + 1))
      gd=${t[$i]:-.}
      [[ "$gd" == /* ]] || gd="$gdir/$gd"
      gdir=$gd
      ;;
    -c) i=$((i + 1)) ;;
    esac
    i=$((i + 1))
  done
  sub=${t[$i]:-}
  args=("${t[@]:$((i + 1))}")
  br=$(git -C "$gdir" symbolic-ref --short HEAD 2>/dev/null || true)
  case "$sub" in
  push) check_push "$br" ${args[@]+"${args[@]}"} ;;
  commit) is_main "$br" && block "do not commit on $br; create a ticket branch first." ;;
  add) check_add ${args[@]+"${args[@]}"} ;;
  esac
done < <(sed -E 's/(&&|\|\||;|\|)/\n/g' <<<"$cmd")

exit 0
