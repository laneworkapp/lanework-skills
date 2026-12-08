---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part 3 lost piped text on main: a ruling or resolution from `/dev/stdin` or `<(...)` is written empty, exit 0. Fixing it here; not released.**

- **Cause**: `settle-question.sh` and `resolve-ticket.sh` gate the input by reading it, then read it again to copy it.
- **Also**: `post-comment.sh --ask` from a here-document is now refused.
- **Gate holes** (non-UTF-8 still written): `file-ticket.sh --why`, `file-question.sh --why`, `--depends`, `--ask`, `found-board.sh --lanes`.
- **To check**: `label-card.sh` refuses an accepted card with `\U0001F600` in a label; `lease.sh` rewrites two nested `tags` rows.
- **Closed**: ten absorbed cards, each with evidence on it. The rest stay open until this lands.
