---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:20:49Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:20:49Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: one optional card name in `union_labels`, guarding the two card reads and the staged write; `label-card.sh` passes it.**

- **Tests first**: one block in `sec_board_writes` of `tests/smoke.sh`, run against unchanged source, then committed alone.
- **Guarded**: `OSError`, `ParseError`, `ValueError`, only with `--card`; without it the exception is re-raised as today.
- **Reason text**: an `OSError` gives its system message alone, because its full string names the staged copy.
- **After the guard**: probe other unreadable shapes for a traceback from a third place.
