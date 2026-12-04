---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:19:00Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:19:00Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence, commit 3378ada3 (shared with card 119ea0fe). Measured in a scratch copy with a stub watch-boards.sh (state file snap-twice-*: prints 'stub attempt N' then scripted CHANGED lines, exits) and a stat shim (attempt 1 equal pair, attempts 2 and 3 crossed). FAIL-BEFORE (unchanged smoke.sh): fold with 0 lines prints 'showed 1 CHANGED line' and 'stub attempt 3'; fold with 1 line prints the same attempt-3 log. PASS-AFTER: 0 lines prints 'showed 0 CHANGED lines, not 2' and 'stub attempt 1'; 1 line prints 'showed 1 CHANGED lines, not 2', 'stub attempt 1' and the CHANGED line. Real tree --only watch: 11 passed, so the pass outcome is unchanged (measured); the skip and both-folds branches are untouched text (reasoned). Raw: c4-before-lines0.txt, c4-before-lines1.txt, c4-after-lines0.txt, c4-after-lines1.txt, c34-pass-after.txt.
