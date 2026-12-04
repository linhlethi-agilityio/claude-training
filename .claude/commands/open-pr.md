---
description: Push the current branch to GitHub, open a pull request, wait for CI and the Claude review, and fix the Important findings
argument-hint: "[ticket id, e.g. ML-008]"
allowed-tools: Bash(git status:*), Bash(git branch:*), Bash(git log:*), Bash(git diff:*), Bash(git add:*), Bash(git commit:*), Bash(git push -u github:*), Bash(git push github:*), Bash(pnpm check:*), Bash(pnpm jest:*), Bash(pnpm test:*), Bash(pnpm lint:*), Bash(pnpm typecheck:*), Bash(gh pr create:*), Bash(gh pr view:*), Bash(gh pr checks:*), Bash(gh pr edit:*), mcp__github__pull_request_read
---

Open a pull request for the current branch and get it to "ready to merge". Running this command is my request to push this branch (never `main`). Don't stop to ask me except for the cases in CLAUDE.md "Stop and ask only when".

1. Check: the branch is not `main`, `git status --porcelain` is clean, and the branch has commits that `github/main` doesn't. Otherwise stop and say why.
2. If `/code-review` hasn't run on this branch since the last commit, run it now and triage with the `review-checklist` skill. Fix confirmed Important findings test-first and commit.
3. For a ticket branch, run the `verifier` subagent on the ticket if it hasn't run since the last commit. Fix any ❌ or Mismatch and commit; if it can't be fixed in 3 rounds, stop and show the report.
4. `git push -u github <branch>`.
5. `gh pr create --repo linhlethi-agilityio/claude-training --base main --head <branch>` with a title in Conventional Commits form (with the ticket id from $ARGUMENTS or the branch name) and an English description, in this order:
   - **For the merger:** the assumed decisions (`Decision (assumed)` lines from the ticket) and the findings left open. This is what I read before merging.
   - **What / Why**, with before/after examples.
   - **Evidence:** the `pnpm check` summary lines and the verifier's Saw section, not just "tested".
   - **Merge danger:** what could break after merge (shared files, data already in the DB, config), or "none".
   - **Screenshots** (UI changes only) and **Out of scope**.
   End the description with the Claude Code attribution line.
6. Wait for the checks (`gh pr checks <n> --watch`). The Claude review only runs when the PR touches `moneylover/**`, `.claude/**` or `.github/workflows/**`; if `gh pr checks` lists no review job, say so in the PR's "For the merger" section and don't wait for one. Read the Claude review: PR comments with `gh pr view <n> --comments`, inline comments with the GitHub MCP `pull_request_read` tool (read only; it is set up at user level, so if it is missing use `gh api repos/linhlethi-agilityio/claude-training/pulls/<n>/comments`, which asks for approval). From the second round on, read only comments posted after the last push; findings on earlier commits were already triaged. Triage every finding with `review-checklist`, checking each one in the code, including the ones marked "Verified".
   - Failed check or confirmed **Important** finding: fix it test-first, commit, `git push github <branch>`, and go back to the start of this step (at most 3 rounds).
   - Should fix / Nit / False positive: don't change the code; list them in the PR description's "For the merger" section with `gh pr edit`.
7. Reply in one short block: PR link, check results, the triage table (finding, Confirmed / False positive, what was done), and "Ready to merge" or what blocks it. Never merge; I merge.
