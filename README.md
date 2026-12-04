# claude-training

Training repo for working with Claude Code on a real app.

- `moneylover/`: the app (Next.js 16, React 19, Supabase, Tailwind 4). See `CLAUDE.md` for commands and conventions.
- `notes/`: tickets, daily notes and the playbook.
- `plugins/ticket-flow/`: a Claude Code plugin that takes a ticket to a green pull request with one human step, the merge. See its [README](plugins/ticket-flow/README.md).

## Install the plugin

```
/plugin install ticket-flow --marketplace linhlethi-agilityio/claude-training
```

In this repo it is already enabled in `.claude/settings.json`; run `claude plugin install ticket-flow@claude-training --scope project` once per clone, then `/ticket-flow:ship-ticket ML-xxx`.
