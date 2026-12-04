---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:15:57Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:15:57Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Self-checking timing in the two-write case, commit 1b67f96c.**

- **Change**: the block in `sec_watch` records `stat -f %m` after each write. Writes in different whole seconds: attempt proves nothing, retried (3 attempts), then a `skip - ...` line, never `ok`. Same second with 1 CHANGED line: retried once, fails only on both tries, and says so.
- **FAIL-BEFORE holds**: with `%m` restored in the script the section went red: `failed on both tries, 1 CHANGED lines` (before3.log), not a skip.
- **PASS-AFTER**: `--only watch` gave `10 passed` in 3 runs, the third with 12 busy loops running (started and stopped by their own pids); 0 skip lines in the loaded run.
