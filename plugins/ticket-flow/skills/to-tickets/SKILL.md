---
name: to-tickets
description: Break a story, spec or plan into tracer-bullet tickets, each with its "Blocked by" edges and the files it touches, so it is clear up front which tickets can run in parallel. Use when the user asks to split work into tickets, plan a feature as tickets, or check which tickets can run at the same time.
---

<!-- Adapted from mattpocock/skills (skills/engineering/to-tickets, commit 58af1d7), MIT License, Copyright (c) 2026 Matt Pocock. See THIRD_PARTY_NOTICES.md at the plugin root. Changes: shortened; tickets are files in the folder from "Ticket flow config" instead of a configured tracker; each ticket lists the files and modules it touches and a "Parallel with" line, because parallel work is decided by file overlap. -->

# To tickets

Split the work into **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it and the files it touches. The point is to know, before anyone starts, which tickets can run in parallel and which must wait.

## 1. Gather context

Read the story, spec or plan the user names, and `## Ticket flow config` in `CLAUDE.md` (ticket folder, id pattern). Explore the code the work lands in, using the repo's own vocabulary. Look for prefactoring that makes the rest easy: "make the change easy, then make the easy change". A prefactor is its own ticket, first.

## 2. Draft vertical slices

- Each slice cuts a narrow but complete path through every layer it needs (data, server, UI, tests). Not one layer at a time.
- A finished slice is demoable or verifiable on its own, and fits in one fresh session.
- **Wide refactors** (one mechanical change across many call sites) are the exception: expand (add the new form beside the old), migrate call sites in batches (each blocked by the expand), contract (remove the old form, blocked by every batch).

## 3. Edges and overlap

For each ticket, list the files and modules it will most likely touch. Then compare every pair:

- **Blocked by:** a ticket that must merge first because this one builds on it.
- **Shares files with:** two tickets that change the same file can't run in parallel as split. Fix it by splitting differently (by layer or file), or order them with a Blocked by edge and say why.
- **Parallel with:** tickets with no edge and no shared file.

## 4. Check with the user

Show the list (title, Blocked by, Touches, Parallel with) and ask: is the granularity right, are the edges right, should anything merge or split? Inside `/ticket-flow:ship-ticket` or when the user said "just go", skip this and mark the split as `Decision (assumed)` in each ticket.

## 5. Write the tickets

One file per ticket in the ticket folder, in dependency order (blockers first), using the repo's id pattern:

```md
# <ID>: <title>

**What to build:** the end-to-end behaviour, from the user's side.
**Blocked by:** <IDs>, or "None (can start now)".
**Touches:** <files or modules> (a forecast, checked again in brainstorming)
**Parallel with:** <IDs>, or "None".

## Acceptance criteria

- [ ] Given ... when ... then ...

## Open questions
```

Avoid code snippets; they go stale. Reply with the dependency order and the groups that can run in parallel.
