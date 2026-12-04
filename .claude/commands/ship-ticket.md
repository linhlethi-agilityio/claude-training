---
description: Take a ticket from notes/tickets/ to a green pull request with no human step until the merge
argument-hint: "<ticket id, e.g. ML-008>"
---

Ship ticket $ARGUMENTS end to end. Running this command is my request to build it, push its branch (never `main`) and open the pull request. Do not stop to ask me anything except for the cases in CLAUDE.md "Stop and ask only when"; for those, stop, write the question into the ticket's `## Open questions` and tell me.

1. **Decide.** Run the `ticket-intake` checks on the ticket. Every open question without a decision gets the proposed answer written as `Decision (assumed): ...` with a one-line reason. If the approach is still open, run the `brainstorming` skill in autonomous mode: pick the recommended approach and write `## Approaches`, the decisions and the dependency note into the ticket. Check file overlap with other open branches and PRs; if this ticket shares files with unmerged work, stop and say which.
2. **Build.** Run the `fix-ticket` skill (branch, failing test, fix, `pnpm check`, commit). Don't wait for plan approval.
3. **Verify.** Run the `verifier` subagent on the ticket. Fix every ❌ or Mismatch, commit, and run it again (at most 3 rounds).
4. **Review.** Run `/code-review` on the branch, then triage with `review-checklist` against `REVIEW.md`. Fix every confirmed **Important** finding test-first and commit; review again after fixes (at most 3 rounds). Keep the Should fix / Nit / False positive list for the PR.
5. **Ship.** Run `/open-pr $ARGUMENTS`. It waits for CI and the Claude review and fixes confirmed Important findings.
6. **Report** in one short block: PR link, check results, the assumed decisions, the findings left for me, and "Ready to merge" or what blocks it. Never merge.
