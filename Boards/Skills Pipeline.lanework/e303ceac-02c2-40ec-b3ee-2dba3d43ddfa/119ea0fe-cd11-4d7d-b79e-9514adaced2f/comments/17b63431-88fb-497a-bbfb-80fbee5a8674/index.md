---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:07:59Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:07:59Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (commit 3 of 4, shared with card c4f7e824): give probe() in sec_watch optional board and log arguments (defaults $PB, $W2, pattern from the folder name) and replace the item 9 case's sleep 2 with probe. Fail-before: scratch copy of tests/, skills/ and the board .schema/ under mktemp with a fswatch shim delaying 4 s for Item9.lanework only; item 9 case red on the unchanged source. Pass-after: same run with the fix, then scoped smoke --only watch in the worktree. Mutant check (watch-boards.sh dropping lane/index.md lines) in the scratch copy only.
