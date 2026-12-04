# ticket-flow

A Claude Code plugin that takes a ticket to a green pull request with **one human step: the merge**.

```
/ticket-flow:ship-ticket ABC-12
```

Claude reads the ticket, decides what is open (and marks those decisions as assumed), builds it test-first, checks it with a fresh-context verifier, reviews and fixes it, opens the PR, waits for CI and the PR review, fixes what they find, and reports "Ready to merge". The human reads the PR and merges. Claude never merges.

## Install

```
/plugin install ticket-flow --marketplace linhlethi-agilityio/claude-training
```

On Claude Code older than 2.1.275, add the marketplace first:

```
/plugin marketplace add linhlethi-agilityio/claude-training
/plugin install ticket-flow@claude-training
```

Or for a whole repo, commit this to `.claude/settings.json`, then each teammate runs `claude plugin install ticket-flow@claude-training --scope project` once:

```json
{
  "extraKnownMarketplaces": {
    "claude-training": { "source": { "source": "github", "repo": "linhlethi-agilityio/claude-training" } }
  },
  "enabledPlugins": { "ticket-flow@claude-training": true }
}
```

Then run `/ticket-flow:setup` once per repo. It adds a `## Ticket flow config` section to `CLAUDE.md` (check command, ticket folder, branch names, remote, review rules, worktree setup, stop list) and a `REVIEW.md` if there is none. Everything in the plugin reads its repo-specific values from there.

## What's inside

| Part | Name | What it does |
|---|---|---|
| Command | `/ticket-flow:ship-ticket <ID>` | Runs every step below without stopping, except for the stop list |
| Command | `/ticket-flow:open-pr [ID]` | Push, PR with "For the merger", Evidence and Merge danger; waits for CI and the PR review; fixes Important findings (3 rounds max) |
| Command | `/ticket-flow:sync-main` | Pull `main` after a merge; list merged branches and worktrees (deletes nothing) |
| Command | `/ticket-flow:setup` | Write the config section into `CLAUDE.md` |
| Skill | `to-tickets` | Split a story into vertical-slice tickets with "Blocked by", "Touches" and "Parallel with" |
| Skill | `ticket-intake` | Zero-questions test; questions go into the ticket |
| Skill | `brainstorming` | Approaches and a file-overlap check; picks one in autonomous mode |
| Skill | `grilling`, `/ticket-flow:grill-me` | Question-by-question stress test, only when a human asks |
| Skill | `fix-ticket` | Build only: failing test, smallest fix, check command, commit |
| Skill | `review-checklist` | Triage of `/code-review`, security and PR review findings against `REVIEW.md` |
| Agent | `verifier` | Fresh context: runs the checks, reports Ran / Saw / Mismatches / Obstacles, fixes nothing |
| Hook | `block-forbidden` | Blocks `--no-verify`, force pushes, pushes and commits to `main`, snapshot updates, adding env files, `reset --hard`, `clean -f`, `branch -D`, `worktree remove --force` |

## When Claude stops

Only for the stop list in the config: schema or migration changes, deleting user data, secrets or auth, a snapshot update, weakening a hook, permission, CI check or ruleset, contradicting a human's decision, a question that belongs to a client, or a check still red after 3 fixes. The question goes into the ticket and the run stops.

## Works well with

- `security-guidance` (Anthropic, `claude-plugins-official`): security review on every turn and on every commit. It fills the gap a diff-only review leaves. Each review is a model call.
- `claude-md-management` (Anthropic): `/revise-claude-md` turns a session's lessons into CLAUDE.md lines.
- A GitHub ruleset on `main`: PR required, CI required, no force push. The hook only sees commands Claude runs.

## Limits

- Plugin commands carry the `ticket-flow:` prefix.
- The check command and other repo-specific commands are not pre-approved by the plugin; add them to the repo's `permissions.allow` so the run doesn't stop on prompts.
- `git push` is pre-approved inside the commands. That is safe only while the hook is on; don't disable it.
- Reading inline PR comments uses the GitHub MCP if it is set up; otherwise `gh api` asks for approval once per read.

## Developing the plugin

- Try a change before publishing: `claude --plugin-dir plugins/ticket-flow`.
- Hook tests: `bash plugins/ticket-flow/hooks/test-block-forbidden.sh`.
- Manifests: `claude plugin validate plugins/ticket-flow` and `claude plugin validate .`.
- Users get the change after `/plugin marketplace update claude-training`.

## Credits

`brainstorming` is adapted from obra/superpowers; `grilling`, `grill-me` and `to-tickets` come from mattpocock/skills. Both MIT; see `THIRD_PARTY_NOTICES.md`.
