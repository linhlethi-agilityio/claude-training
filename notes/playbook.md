# How I work with Claude — Linh Le (Developer)

Full page: https://claude.ai/artifact/BuFAh7qUre7DSgxJJsBCTJ. This file is the short version kept in the repo.

## Flow: one command, one human step

I type `/ticket-flow:ship-ticket ML-008`. The workflow is a plugin, `plugins/ticket-flow/`, so other repos can install it. Claude runs every step below without stopping; I read the PR and merge.

| Step | Tool | Who |
|---|---|---|
| Is the ticket ready? | `ticket-intake`: open questions get `Decision (assumed):` | Claude |
| Approaches | `brainstorming` in autonomous mode, file-overlap check | Claude |
| Build | `fix-ticket`, `pnpm check` until green | Claude |
| Verify | `verifier` subagent; Claude fixes mismatches (3 rounds max) | Claude |
| Review | `/code-review` + `review-checklist`; Claude fixes Important findings | Claude |
| Ship | `/ticket-flow:open-pr`: push, PR, CI + Claude review, fixes Important findings | Claude |
| **Merge** | Read the PR's "For the merger" section (assumed decisions, open findings), Evidence, Merge danger | **Me** |
| After merge | `/ticket-flow:sync-main` | Claude |

Claude stops early only for the stop list in CLAUDE.md `## Ticket flow config`: migrations or the schema, deleting user data, secrets or auth, a snapshot update, weakening a guard, contradicting a decision I wrote, a client's question, or a check still red after 3 fixes. Each step also runs on its own; `/ticket-flow:grill-me` only when I want a design stress-tested. Claude never merges.

## Prompts I no longer type

| Old prompt | Replaced by |
|---|---|
| "Fix [ticket] with the fix-ticket skill. Follow the decisions. Plan first." | Skill description triggers on "Fix ML-xxx"; the skill follows the ticket's decisions and shows a plan first. |
| "Triage the findings with the review-checklist skill." | A fixed step in `/ticket-flow:open-pr`; the Claude review on every PR follows the same checklist. |
| "Check [story] with the ticket-intake skill." | Skill description triggers on "is it ready to build?". |
| "Use git log and the tickets only, don't invent anything." | Standing rule in CLAUDE.md. |
| "Commit only, don't push." / "Triage and wait for me." | `ship-ticket` and `open-pr` push the branch and fix Important findings themselves. The hook blocks pushes to `main`; the ruleset blocks merging without a green `unit`. |
| "Plan first and wait for my approval." | Decisions Claude makes are written as `Decision (assumed):` in the ticket and listed in the PR; I check them once, at merge. |

Rule of thumb: a skill description replaces "use skill X", a skill step replaces a repeated instruction, CLAUDE.md holds standing rules, and permissions, hooks and the GitHub ruleset enforce what must never happen.

## Plugins and skills I checked

Read from source on 4 Dec 2026: `anthropics/claude-plugins-official` (`e599fbc`), `obra/superpowers` (`22f0b46`), `mattpocock/skills` (`58af1d7`).

| What | Decision | Why |
|---|---|---|
| `security-guidance` | Enabled | Security review on every turn and an agent review on every commit that traces data across files. It covers what a diff-only review misses. Each review is a model call. |
| `claude-md-management` | Enabled | `/revise-claude-md` is "twice means write it down" as a command. No hooks. |
| mattpocock `to-tickets` | Adapted into the plugin | Tickets get "Blocked by", plus "Touches" and "Parallel with" from me, so overlap shows up when the work is split. |
| `code-review`, `pr-review-toolkit` | Not used | Same job as `/code-review` + `REVIEW.md`. |
| `commit-commands` | Not used | Same as `open-pr`; its `clean_gone` runs `git branch -D` and `worktree remove --force`. |
| `feature-dev` | Not used | Waits for my approval in two phases; the flow has one human step. |
| `ralph-loop` | Not used | Loops until "done" (up to 50 rounds); `ship-ticket` stops after 3. |
| `hookify` | Not used | `block-forbidden` already covers the rules; hookify runs Python on every tool call. |
| The whole Superpowers plugin | Not used | `using-superpowers` forces a skill before every reply and `brainstorming` waits for approval. Adapted parts only. |
| `typescript-lsp` | Optional | Needs `typescript-language-server` installed globally. |

## Default task prompt

For anything that isn't a ticket yet:

```
Goal: [what I want and why].
Done when: [checkable criteria, e.g. pnpm check passes, the page shows Y].
Context: [files, constraints, what's out of scope].
Before doing anything, tell me your plan and the riskiest step.
If something is unclear, ask me instead of guessing.
```

## Habits

- **Twice means write it down.** The same mistake twice becomes a CLAUDE.md line or a check; the same explanation twice becomes a skill.
- **Read the risky parts first.** "Summarize the diff and show me the 3 riskiest spots", then I read those spots in full.
- **Evidence, not "tested".** PRs carry the `pnpm check` output and a Merge danger line.
- **Context hygiene:** `/context` when unsure what fills the window, `/compact [what to keep]` mid-task, `/clear` or a new session for unrelated work, a subagent for heavy reading, and a handoff file when a session is full.

## Parallel work

Tickets run in parallel only if they touch different files. ML-006 and ML-007 both changed `actions/transaction.ts`, its test and `TransactionForm`, so ML-006 had to wait for ML-007. Check overlap while brainstorming, then split by layer or file, or order the tickets.

## Guardrails

- Hooks: `block-forbidden` (no `--no-verify`, force push, direct push to `main`, commits on `main`, `jest -u`, `.env*`, `reset --hard`, `clean -f`, `branch -D`), `format-on-edit` (Prettier).
- Git hooks: pre-commit `pnpm check` (typecheck + lint + tests), pre-push build.
- GitHub: `Tests` workflow and Claude review on every PR; ruleset on `main` (PR required, `unit` must pass, no force push).
- Secrets go only into the program that asks for them (browser, `gh secret set`), never into chat.

## Mistakes I don't want to repeat

- Ran `jest -u` in the wrong checkout: check the branch first.
- Merged with untriaged review findings, and a security fix with no review.
- Trusted a "Verified" review finding that named a file that doesn't exist.
- Pasted a token into chat.
- Split two tickets that shared files and called it parallel work.
- Stopped Claude at five steps per ticket to approve things the gates already check; now the merge is the only human step.
