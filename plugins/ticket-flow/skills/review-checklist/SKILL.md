---
name: review-checklist
description: Review a branch, PR or diff with the team checklist (correctness → tests → readability → security basics → scope) and the repo's review rules file. Use when the user asks to review code, a PR, a branch before merge, or to self-review before opening a PR. Also use to triage findings from /code-review, /security-review, the security-guidance plugin or the Claude review on a PR.
---

# Team review checklist

Review in this order and do not skip a section. A clean section gets one line ("Tests: nothing found").

## 0. Scope the review

- Diff: `gh pr diff <n>` for the PR the user names, or `git diff <remote>/main...HEAD` for the current branch (remote from `## Ticket flow config` in `CLAUDE.md`; `origin` in a GitHub Actions checkout).
- Ticket: the branch name holds the id. Read the ticket; its decisions and acceptance criteria are the spec.
- Read the changed files in full, not only the hunks, and the callers of any changed function.
- Read the review rules file named in the config (usually `REVIEW.md`): what counts as **Important**, the `Repo rules`, what to skip, the nit cap. Its rules win over this checklist where they differ.
- Start the report with the **3 riskiest spots** in the diff (`file:line` and why), so the human reads those first.

## 1. Correctness

- Every acceptance criterion is met, or the gap is stated.
- Edge cases: `0`, negative, empty string, `null`/`undefined`, decimals, very large numbers, today/timezone boundaries.
- The `Repo rules` in the review rules file hold (domain rules such as money types, data-flow and caching rules).
- Prove suspected bugs before reporting them: run the code or a temporary test when it is cheap.

## 2. Tests

- New or changed behaviour has a test where the repo keeps tests.
- The test fails without the fix (check it, or ask the author how they checked).
- Anything that renders "today" uses a frozen clock.
- Snapshot changes are explained; a snapshot updated only to go green is Important.
- The check command passes.

## 3. Readability and conventions

- The conventions in `CLAUDE.md` (imports, exports, naming, styling helpers).
- Clear names, no dead code, no debug logging, no commented-out code, no duplicated helper where one exists.

## 4. Security basics

- No secrets, keys or real passwords; no env files except the sample.
- Server code does not trust client input: the user id comes from the session, not a parameter; inputs are validated on the server too.
- Queries that read or change user data filter by owner, including update and delete by id.
- No raw HTML from user data; error messages shown to users don't leak internals.
- Pre-existing issues found here are reported as "existing, out of scope" with a suggested ticket, not fixed in this branch.

## 5. Scope

- Only files the ticket needs. No unrelated refactor or formatting churn.
- No schema or migration change unless the ticket says so.
- Commits: Conventional Commits with the ticket id, small, test + fix together.
- PR description has For the merger / What / Why / Evidence / Merge danger / Out of scope, plus Screenshots for UI changes.

## Output

One list, most severe first. Each item:

- **Severity:** Important / Should fix / Nit (as in the review rules file; Important must be fixed before merge)
- **Where:** `path:line`
- **What and why**, then **Suggested fix** (concrete, small)
- **Status:** Verified (reproduced or run) or Suspected

End with a verdict: **Approve** or **Request changes**, and the check result.

Rules:

- Every comment must be actionable. Never invent issues to reach a number.
- When triaging another reviewer's output, mark each finding Confirmed / False positive (with the reason), checking each one in the code, even when it says "Verified".
- Do not edit code during a review unless the user asks or `/ticket-flow:ship-ticket` / `/ticket-flow:open-pr` is fixing Important findings. Ask before posting comments on GitHub.
