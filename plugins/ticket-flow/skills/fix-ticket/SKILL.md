---
name: fix-ticket
description: Build the fix for a ticket whose decisions are already written - branch, failing test first, minimal fix, verify, update the ticket, commit. Use when the user asks to fix, implement or work on a ticket by id (e.g. ML-004, ABC-12).
---

# Fix a ticket

Build only. Deciding what to build happens before (`ticket-intake`, `brainstorming`, `/ticket-flow:grill-me`); review and the pull request happen after (`verifier`, `/code-review` + `review-checklist`, `/ticket-flow:open-pr`). Read `## Ticket flow config` in `CLAUDE.md` for the commands, ticket folder, branch names and stop list; if it is missing, stop and suggest `/ticket-flow:setup`.

## 1. Check the ticket is ready

- Read the ticket and the files it names.
- Every open question must have a **Decision:** or **Decision (assumed):** line. Follow the decisions; never re-decide them. If one is missing, or the approach is still open: inside `/ticket-flow:ship-ticket`, run the `brainstorming` skill in autonomous mode first; run on its own, stop and suggest `brainstorming` or `/ticket-flow:ship-ticket` instead of guessing.
- Reproduce the bug first (a temporary test, a build or the UI). Don't trust the ticket's hypotheses until you have run them.
- Write a short plan (files to change, the failing test, how you'll verify) and keep going. Wait for approval only if the user asked to see the plan, or a stop-list case applies.

## 2. Branch

Create the branch from the config's pattern off an up-to-date `main`, as its own command. Inside `/ticket-flow:ship-ticket` the branch already exists; stay on it. Never work on `main`. In a new worktree, run the config's worktree setup first.

## 3. Failing test, then fix

- Add the test where the repo keeps tests for that code. Run only that file (single-test command) and confirm it fails **for the right reason**.
- Make the smallest fix that passes it. No unrelated refactoring.
- Anything that depends on "today" needs a frozen clock.
- Snapshots: a failing snapshot is a bug until proven otherwise. Find the cause; if the code is wrong, fix the code. If the snapshot itself must change, stop and show the diff with your reason (it is on the stop list, and the plugin's hook blocks snapshot updates).

## 4. Verify

Run the check command until it passes, plus the build command if the change touches config, env or server code.

## 5. Update the ticket and commit

- Ticket: `Status` → `Fixed on branch <branch>`; tick only the acceptance criteria you verified.
- Commits (Conventional Commits with the ticket id, never `--no-verify`): `fix(<ID>): <what changed>` with its test, then `docs(<ID>): <ticket update>`.

Inside `/ticket-flow:ship-ticket`, continue with the next step. Run on its own, tell the user the next step: the `verifier` agent, `/code-review` with `review-checklist`, then `/ticket-flow:open-pr`.
