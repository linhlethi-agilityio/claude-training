---
name: ticket-intake
description: Developer intake for a story or ticket - run the zero-questions test, map the ticket to the code, and write every open question into the ticket (never ask in chat, never assume silently). Use when the user shares a brief, a story, a ticket pack or a spec and asks whether it is ready to build, or asks to review a ticket before implementation.
---

# Ticket intake (developer side)

Questions go **in the ticket**, never only in chat. Do not write code in this skill. Read `## Ticket flow config` in `CLAUDE.md` for the ticket folder and where client questions go.

## 1. Read

The brief, the story, its acceptance criteria, any spec or QA matrix, and the architecture notes in `CLAUDE.md`.

## 2. Map the ticket to the code

For each criterion, name where it would land in this repo's architecture (data, queries, server actions or API, cached reads, UI, components) and which repo rules apply (the `Repo rules` in the review rules file). A schema or migration change must be stated in the ticket.

## 3. Zero-questions test

Ask: "Could I implement and test this from the ticket alone?" Check each item:

| Check | Typical gap |
|---|---|
| Actor and entry point | Which page or button starts it? Logged-in only? |
| Data | Fields, types, required/optional, limits, defaults |
| Rules | Validation messages, sorting, filtering, ownership |
| States | Empty, loading, error, success; what happens after submit |
| Edge cases | Zero, negative, very long text, duplicates, deleted parents, dates and time zones |
| Permissions | Can a user see or change another user's data? |
| State and components | Where the state lives (DB, URL, component), which component owns it |
| Navigation | Tab switch, page change, reload, back button: kept, reset or saved? |
| Dependencies | Which tickets must land first, which share files (see `to-tickets`) |
| Out of scope | What is explicitly not built |
| Acceptance | Every criterion is Given/When/Then and testable |

For a fair test of a ticket pack, run it in a fresh session in plan mode with only the ticket and the repo: a session that already discussed the feature fills gaps from memory.

## 4. Write the questions into the ticket

Append to `## Open questions` (create it if missing):

```md
- [ ] Q<n> (dev, <date>): <question>. Options: A) ... B) ... Proposed: A, because ...
```

One question per line, numbered, each with options and a proposed answer. If the config names a log for client questions, add them there too. The number of questions is the planning-quality score of the ticket.

## 5. Report

Per story: **Ready** / **Not ready (n questions)**, the code areas it touches, and a rough size (S/M/L).

## Inside `/ticket-flow:ship-ticket`

Don't wait for answers. Below each question that is not on the config's stop list, write `Decision (assumed): <the proposed option>, because ...` and keep going; the merger checks these in the PR. Questions on the stop list (including any question that belongs to a client) stay open and stop the run.
