---
description: Take a ticket to a green pull request with no human step until the merge
argument-hint: "<ticket id, e.g. ML-008>"
allowed-tools: Bash(git status:*), Bash(git branch:*), Bash(git log:*), Bash(git diff:*), Bash(git fetch:*), Bash(git pull --ff-only:*), Bash(git switch:*), Bash(git worktree list:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*), Bash(gh pr list:*), Bash(gh pr create:*), Bash(gh pr view:*), Bash(gh pr checks:*), Bash(gh pr edit:*), mcp__github__pull_request_read
---

Ship ticket $ARGUMENTS end to end. Running this command is my request to build it, push its branch (never the default branch) and open the pull request.

Read `## Ticket flow config` in `CLAUDE.md` first: commands, ticket folder, branch names, remote, review rules and the stop list come from there. If it is missing, stop and tell me to run `/ticket-flow:setup`.

Don't stop to ask me anything except for the cases in the config's stop list. For those, write the question into the ticket's `## Open questions`, commit it on the ticket branch, stop and tell me. Commands the check command needs may still ask for approval; list any approval prompts in the report so they can be added to the repo's permissions.

0. **Branch first.** From a clean, up-to-date `main`, create the ticket branch (config's branch pattern) as its own command. Every later edit, including the ticket file, happens on this branch.
1. **Decide.** Run the `ticket-intake` skill on the ticket. If the approach is still open, run the `brainstorming` skill in autonomous mode. Every open question ends with a `Decision:` or `Decision (assumed):` line. If the ticket shares files with unmerged work (`git branch -a`, `git worktree list`, `gh pr list`) and has no "Blocked by" that orders them, stop and say which. Commit the ticket as `docs(<ID>): decisions`.
2. **Build.** Run the `fix-ticket` skill on this branch (failing test, fix, check command, commit). Don't wait for plan approval.
3. **Verify.** Run the `verifier` agent on the ticket. Fix every ❌ or Mismatch, commit, run it again (at most 3 rounds).
4. **Review.** Run `/code-review` on the branch, then triage with the `review-checklist` skill. Fix every confirmed **Important** finding test-first and commit; review again after fixes (at most 3 rounds). Keep the Should fix / Nit / False positive list for the PR.
5. **Ship.** Run `/ticket-flow:open-pr $ARGUMENTS`. It waits for CI and the PR review and fixes confirmed Important findings.
6. **Report** in one short block: PR link, check results, the assumed decisions, the findings left for me, any approval prompts that appeared, and "Ready to merge" or what blocks it. Never merge.
