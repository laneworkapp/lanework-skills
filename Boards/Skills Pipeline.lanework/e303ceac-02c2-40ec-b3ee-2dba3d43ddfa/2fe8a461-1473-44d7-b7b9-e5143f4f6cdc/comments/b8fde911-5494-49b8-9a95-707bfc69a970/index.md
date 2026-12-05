---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:51:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:51:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: one change in `Document.title`, as the counsel record decides.**

- **Code**: plain branch only; cut the trailing ` #` comment, then return null for exactly `~`, `null`, `Null`, `NULL`.
- **Test first**: one block in `sec_lane_actors` after the comment-only title case; asserts the whole "outside the set" line, so both directions are covered. No `validate` call (the board does not validate).
- **Not touched**: `heal-board.py`, `read-board.sh`, `lib.sh`, docs.
