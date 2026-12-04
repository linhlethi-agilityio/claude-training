---
name: fix-ticket
description: Build the fix for a ticket from notes/tickets/ (e.g. ML-004) whose decisions are already written - branch, failing test first, minimal fix, verify, update the ticket, commit. Use when the user asks to fix, implement or work on an ML-xxx ticket.
---

# Fix a ticket

Build only. Deciding what to build happens before (`ticket-intake`, `brainstorming`, `/grill-me`); review and the pull request happen after (`/code-review` + `review-checklist`, then `/open-pr`).

## 1. Check the ticket is ready

- Read the ticket in `notes/tickets/<ID>-*.md` and the files it names.
- Every open question must have a **Decision:** or **Decision (assumed):** line. Follow the decisions; never re-decide them. If one is missing, or the approach is still open: inside `/ship-ticket`, run the `brainstorming` skill in autonomous mode first; run on its own, stop and suggest `brainstorming` or `/ship-ticket` instead of guessing.
- Reproduce the bug first (a temporary test, `pnpm build` or the UI). Don't trust the ticket's hypotheses until you have run them.
- Write a short plan (files to change, the failing test, how you'll verify) and keep going. Wait for approval only if the user asked to see the plan, or a CLAUDE.md "Stop and ask only when" case applies.

## 2. Branch

`git switch -c fix/<ID>-<short-slug>` from an up-to-date `main`, as its own command. Inside `/ship-ticket` the branch already exists; stay on it. Never work on `main`.

## 3. Failing test, then fix

- Add the test next to the code in `__test__/`. Run only that file (`pnpm jest <path>`) and confirm it fails **for the right reason**.
- Make the smallest fix that passes it. No unrelated refactoring.
- Anything that depends on "today" needs `jest.useFakeTimers({ now })`.
- Snapshots: a failing snapshot is a bug until proven otherwise. Find the cause; if the code is wrong, fix the code. If the snapshot itself must change, stop and show the diff with your reason (the hook blocks `jest -u`, and this is a CLAUDE.md "Stop and ask only when" case).

## 4. Verify

From `moneylover/`: `pnpm check` (typecheck + lint + tests) until it passes, plus `pnpm build` if the change touches config, env or server code. In a worktree, run `pnpm install` and copy `.env.local` from the main checkout first (gitignored; never commit it).

## 5. Update the ticket and commit

- Ticket: `Status` → `Fixed on branch fix/<ID>-...`; tick only the acceptance criteria you verified.
- Commits (Conventional Commits, never `--no-verify`): `fix(<ID>): <what changed>` with its test, then `docs(<ID>): <ticket update>`.

Inside `/ship-ticket`, continue with the next step. Run on its own, tell the user the next step: the `verifier` subagent on the ticket, `/code-review` with `review-checklist`, then `/open-pr`.
