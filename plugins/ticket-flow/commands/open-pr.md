---
description: Push the current branch, open a pull request, wait for CI and the PR review, and fix the Important findings
argument-hint: "[ticket id, e.g. ML-008]"
allowed-tools: Bash(git status:*), Bash(git branch:*), Bash(git log:*), Bash(git diff:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*), Bash(gh pr create:*), Bash(gh pr view:*), Bash(gh pr checks:*), Bash(gh pr edit:*), mcp__github__pull_request_read
---

Open a pull request for the current branch and get it to "ready to merge". Running this command is my request to push this branch (never the default branch). Read `## Ticket flow config` in `CLAUDE.md` for the remote, GitHub repo, check command, review rules and stop list; if it is missing, stop and tell me to run `/ticket-flow:setup`. Don't stop to ask me except for the cases in the stop list.

1. Check: the branch is not `main`, `git status --porcelain` is clean, and the branch has commits that `<remote>/main` doesn't. Otherwise stop and say why.
2. If `/code-review` hasn't run on this branch since the last commit, run it now and triage with the `review-checklist` skill. Fix confirmed Important findings test-first and commit.
3. For a ticket branch, run the `verifier` agent on the ticket if it hasn't run since the last commit. Fix any ❌ or Mismatch and commit; if it can't be fixed in 3 rounds, stop and show the report.
4. `git push -u <remote> <branch>`.
5. `gh pr create --repo <owner/repo> --base main --head <branch>` with a title in Conventional Commits form (with the ticket id from $ARGUMENTS or the branch name) and an English description, in this order:
   - **For the merger:** the assumed decisions (`Decision (assumed)` lines from the ticket) and the findings left open. This is what the human reads before merging.
   - **What / Why**, with before/after examples.
   - **Evidence:** the check command's summary lines and the verifier's Saw section, not just "tested".
   - **Merge danger:** what could break after merge (shared files, data already in the DB, config), or "none".
   - **Screenshots** (UI changes only) and **Out of scope**.
   End the description with the Claude Code attribution line.
6. Wait for the checks (`gh pr checks <n> --watch`). If no review job appears in the list (path filters, drafts), say so under "For the merger" and don't wait for one. Read the PR review: PR comments with `gh pr view <n> --comments`, inline comments with the GitHub MCP `pull_request_read` tool (read only; if it is missing, `gh api repos/<owner/repo>/pulls/<n>/comments`, which asks for approval). After a push, wait until the review job has run on the new head commit, then read only comments posted after that push. Triage every finding with `review-checklist`, checking each one in the code, including the ones marked "Verified".
   - Failed check or confirmed **Important** finding: fix it test-first, commit, push, and go back to the start of this step (at most 3 rounds).
   - Should fix / Nit / False positive: don't change the code; list them under "For the merger" with `gh pr edit`.
7. Reply in one short block: PR link, check results, the triage table (finding, Confirmed / False positive, what was done), and "Ready to merge" or what blocks it. Never merge; a human merges.
