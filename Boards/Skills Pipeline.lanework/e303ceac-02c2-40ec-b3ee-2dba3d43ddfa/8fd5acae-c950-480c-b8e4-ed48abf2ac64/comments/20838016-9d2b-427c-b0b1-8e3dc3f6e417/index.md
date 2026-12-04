---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:17:39Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:17:39Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: read `kind` trimmed and lowercased in both scripts, test first.**

- **Files**: `skills/watch/scripts/arm-pass.sh` (`row()`, owner test plus header), `skills/work/scripts/lint-waiting-clears.sh` (`comment_row()` kind match plus header), `tests/smoke.sh` (one block in `arm_pass`, one in `lint_waiting`).
- **Decided**: only the `kind` reads the body names change; the agent tests in `arm-pass.sh` stay.
- **Order**: smoke cases first against the unchanged scripts, then the fix.
