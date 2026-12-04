---
description: Take a ticket from notes/tickets/ to a green pull request with no human step until the merge
argument-hint: "<ticket id, e.g. ML-008>"
allowed-tools: Bash(git status:*), Bash(git branch:*), Bash(git log:*), Bash(git diff:*), Bash(git fetch github:*), Bash(git pull --ff-only github main:*), Bash(git switch:*), Bash(git worktree list:*), Bash(git add:*), Bash(git commit:*), Bash(git push -u github:*), Bash(git push github:*), Bash(pnpm install:*), Bash(pnpm check:*), Bash(pnpm jest:*), Bash(pnpm test:*), Bash(pnpm lint:*), Bash(pnpm typecheck:*), Bash(pnpm build:*), Bash(gh pr list:*), Bash(gh pr create:*), Bash(gh pr view:*), Bash(gh pr checks:*), Bash(gh pr edit:*), mcp__github__pull_request_read
---

Ship ticket $ARGUMENTS end to end. Running this command is my request to build it, push its branch (never `main`) and open the pull request. Do not stop to ask me anything except for the cases in CLAUDE.md "Stop and ask only when"; for those, write the question into the ticket's `## Open questions`, commit it on the ticket branch, stop and tell me. Some commands outside the list above may still ask for approval; note which ones in the report so they can be added.

0. **Branch first.** From a clean, up-to-date `main` (`git fetch github`, `git pull --ff-only github main`), create the ticket branch `fix/<ID>-<short-slug>` (or `feat/`) as its own command. Every later edit, including the ticket file, happens on this branch, never on `main`.
1. **Decide.** Run the `ticket-intake` checks on the ticket. Every open question without a decision gets the proposed answer written as `Decision (assumed): ...` with a one-line reason. If the approach is still open, run the `brainstorming` skill in autonomous mode: pick the recommended approach and write `## Approaches`, the decisions and the dependency note into the ticket. Check file overlap with other open branches and PRs (`git branch -a`, `git worktree list`, `gh pr list`); if this ticket shares files with unmerged work, stop and say which. Commit the ticket as `docs(<ID>): decisions`.
2. **Build.** Run the `fix-ticket` skill on the branch you already created (failing test, fix, `pnpm check`, commit). Don't wait for plan approval.
3. **Verify.** Run the `verifier` subagent on the ticket. Fix every ❌ or Mismatch, commit, and run it again (at most 3 rounds).
4. **Review.** Run `/code-review` on the branch, then triage with `review-checklist` against `REVIEW.md`. Fix every confirmed **Important** finding test-first and commit; review again after fixes (at most 3 rounds). Keep the Should fix / Nit / False positive list for the PR.
5. **Ship.** Run `/open-pr $ARGUMENTS`. It waits for CI and the Claude review and fixes confirmed Important findings.
6. **Report** in one short block: PR link, check results, the assumed decisions, the findings left for me, any approval prompts that appeared, and "Ready to merge" or what blocks it. Never merge.
