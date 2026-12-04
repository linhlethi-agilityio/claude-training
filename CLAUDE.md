# claude-training

Training repo. The app lives in `moneylover/` (Next.js 16 + React 19 + Supabase + Tailwind 4). Bug tickets live in `notes/tickets/`.

## Commands (run from `moneylover/`, use pnpm)

- Install: `pnpm install` · Dev: `pnpm dev` (http://localhost:3000)
- **Verify your work with `pnpm check`** (typecheck + lint + all tests). Run it until it passes before saying a change is done.
- Test: `pnpm test` · single file: `pnpm jest <path>` · Lint: `pnpm lint` · Types: `pnpm typecheck`
- Build: `pnpm build`. Needs `.env.local` (copy `.env.sample`); see ticket ML-001.
- Git hooks: pre-commit runs `pnpm check`; pre-push runs `build`.
- Ticket flow: `/ship-ticket ML-xxx` runs every step without stopping; **the only human step is the merge**. Each step also works on its own:
  1. Decide: `ticket-intake` (is it ready?), `brainstorming` (approaches). Claude picks and writes the decisions into the ticket; a decision I didn't make is marked `Decision (assumed):`. `/grill-me` only when I ask for it.
  2. Build: `fix-ticket` (branch, failing test, fix, verify, commit).
  3. Review: the `verifier` subagent checks the change against the ticket; `/code-review`; then `review-checklist` against `REVIEW.md`. Claude fixes Important findings itself and lists the rest in the PR.
  4. Ship: `/open-pr` (push, PR, wait for CI + Claude review, fix Important findings). I read the PR and merge on GitHub, then `/sync-main`.
- **Stop and ask only when** the next step would change `supabase/migrations/` or the schema, delete or rewrite user data, touch secrets or auth rules, update a snapshot, or contradict a decision I wrote; or when the same check is still red after 3 fix attempts. Everything else: decide, write it down, keep going.
- Capstone (`notes/capstone/`): ask questions only in the tickets.
- Parallel work: before running tickets in parallel worktrees, check which files each one touches. Tickets that share files can't run in parallel as split; split them by layer or file, or order them.
- Remote: `github` (GitHub) only: PRs, CI, Claude review and merges all happen there.
- Hooks (`.claude/settings.json`): Bash commands from "Never do" are blocked; edited files in `moneylover/` are formatted with Prettier.
- Browser checks: `playwright` MCP server (`.mcp.json`, uses Edge). Start `pnpm dev` first, then drive http://localhost:3000.

## Architecture

- `libs/`: Supabase queries · `services/`: cached reads (`'use cache'` + `cacheTag`) · `actions/`: server mutations (`'use server'` + `updateTag`)
- `app/`: routes · `ui/`: page-level content · `components/`: reusable UI, one folder each with `index.tsx`
- Amounts and balances are whole numbers (`bigint` in DB); see ticket ML-003.

## Conventions

- Import via `@/` aliases and barrel `index.ts` files; group imports under comments (`// Constants`, `// Utils`, `// Components`, ...).
- Named exports, arrow function components, Tailwind classes merged with `cn()`.
- Prettier: single quotes, semicolons, trailing commas, width 100.
- Tests sit next to the code in `__test__/`; anything that renders "today" needs a frozen clock (`jest.useFakeTimers({ now })`).
- Conventional Commits with ticket id: `fix(ML-003): ...`, `docs: ...`. One branch per ticket, small commits.
- Repo content (code, notes, tickets, commits, PRs) is in English.
- Notes, reports and release notes use facts from git, tickets and transcripts only. A number or result you can't find is written as TODO, never guessed.

## Never do

- Never commit to `main` directly or push without the user asking.
- Never commit `.env*` files other than `.env.sample`, or paste real keys anywhere.
- Never use `--no-verify`, and never run `jest -u` to make a failing snapshot pass without finding the cause.
- Never change `supabase/migrations/` or the DB schema unless the ticket says so.
- Never mix unrelated changes into a ticket's branch.
