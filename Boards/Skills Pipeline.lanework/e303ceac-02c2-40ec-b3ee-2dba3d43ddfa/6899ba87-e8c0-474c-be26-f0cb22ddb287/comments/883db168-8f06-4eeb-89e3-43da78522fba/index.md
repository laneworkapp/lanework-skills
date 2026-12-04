---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:04:53Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:04:53Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: `%Fm` in `snap()`, header worded for a write, two-write smoke case.**

- **Test first**: a block in `sec_watch` of `tests/smoke.sh`, after the comment-post case: scratch board, one card `order` 1111 then 2222 (same size) 0.6 s apart from just after a second boundary; expects 2 `CHANGED` lines for the card.
- **Fix**: `stat -f '%Fm %z %N'` in `skills/watch/scripts/watch-boards.sh`, header sentence says a path that appeared, vanished or was written (a bare touch counts).
- **Gate**: `bash tests/smoke.sh --only watch` (scoped), FAIL-BEFORE at 550aedc4 first.
