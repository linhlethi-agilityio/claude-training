---
description: Add the "Ticket flow config" section the ticket-flow plugin reads to this repo's CLAUDE.md
---

Set up this repo for the ticket-flow plugin. Every skill, command and the `verifier` read their repo-specific values from a `## Ticket flow config` section in the root `CLAUDE.md`.

1. If `CLAUDE.md` already has `## Ticket flow config`, show it, list any key from the template below that is missing, and stop.
2. Find the values from the repo, don't ask for what you can look up:
   - check, single-test and build commands: `package.json` scripts, `Makefile`, `pyproject.toml`, CI workflows;
   - ticket folder and id pattern: an existing `tickets/` or `notes/tickets/` folder, or branch names in `git log`;
   - remote and GitHub repo: `git remote -v`;
   - review rules: an existing `REVIEW.md`;
   - worktree setup: what CI installs and which env files the app needs (name the file, never read it).
3. Append the section below to `CLAUDE.md` with the values filled in. Mark anything you could not find as `TODO` and list those at the end of your reply.
4. If there is no review rules file, create `REVIEW.md` from the outline at the end of this command.

Template:

```md
## Ticket flow config

Read by the ticket-flow plugin.

- Check: `<one command that runs typecheck + lint + all tests>`
- Single test: `<command> <path>`
- Build: `<command>` (run when a change touches config, env or server code)
- Tickets: `<folder>/<ID>-*.md`, ids like `<ABC-123>`; questions for a client go in `<log file or "the ticket">`
- Branches: `fix/<ID>-<slug>` or `feat/<ID>-<slug>` from `main`
- Remote: `<remote name>`; GitHub repo `<owner/repo>`
- Review rules: `REVIEW.md`
- Worktree setup: `<install command>`; copy `<env file>` from the main checkout (never commit it)
- Stop and ask only when the next step would:
  - change the database schema or migrations, unless the ticket says so;
  - delete or rewrite user data;
  - touch secrets or auth rules;
  - update a snapshot;
  - weaken a hook, permission, CI check or branch ruleset;
  - contradict a decision a human wrote (Claude may revise its own `Decision (assumed)` lines and note the change);
  - answer a question that belongs to a client;
  - or when the same check is still red after 3 fix attempts.
```

REVIEW.md outline: `What to look for, in order` (bugs, security, spec, tests), `Important (must be fixed before merge)`, `Repo rules` (the domain and architecture rules a reviewer can't guess), `Not important here`, `Format` (labels Important / Should fix / Nit, Verified / Suspected, at most 5 nits, the 3 riskiest spots first).
