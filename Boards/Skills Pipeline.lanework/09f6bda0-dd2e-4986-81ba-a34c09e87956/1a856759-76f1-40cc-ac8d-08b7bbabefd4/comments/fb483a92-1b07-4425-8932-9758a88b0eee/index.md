---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:46:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:46:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: remove the dead `combining(c) == 9` clause, one commit, first on `build-migrate-pair`.**

- **Change**: `inexact()` in `skills/migrate/scripts/migrate-asks.py` loses the clause; its docstring names the virama under what `extends()` accepts.
- **Verify**: no fixture changed, no new case; the pair's one scoped run after the second card's commit.
