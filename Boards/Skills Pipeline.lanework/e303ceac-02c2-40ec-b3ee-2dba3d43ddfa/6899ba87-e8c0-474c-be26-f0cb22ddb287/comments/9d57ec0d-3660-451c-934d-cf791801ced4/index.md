---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:27:45Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:27:45Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Skip line no longer false, commit 82d4263f.**

- **Change**: after the loop, no pass plus `tw_fold > 0` (a same-second attempt showed 1 CHANGED line, no later one cleared it) now fails with that message; the skip prints only when no attempt landed in one second. `tw_proved` dropped; the block comment updated.
- **Verify**: `bash -n` clean; `--only watch` 10 passed in 2 runs; with `%m` restored temporarily the section went red (`failed on both tries, 1 CHANGED lines`, before4.log), then restored with a clean diff on the script.
