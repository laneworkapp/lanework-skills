---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:18:58Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:18:58Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence, commit 3378ada3 (shared with card c4f7e824). Measured in a scratch copy of tests/, skills/ and the board .schema/ under a mktemp dir, with a fswatch shim (sleep 4 only when its arguments name Item9.lanework): FAIL-BEFORE on the unchanged smoke.sh: section watch stopped after 10 ok with 'item 9: an edit to index.md was not reported', rc 1. PASS-AFTER, same shim, fixed smoke.sh: 11 passed, rc 0. Mutant (watch-boards.sh output filtered with grep -v lane/index.md, scratch only): rc 1 at 'item 9: an edit to lane/index.md was not reported'. Real tree, no shim: --only watch 11 passed, 0 skips. probe() takes optional board and log; other probe calls unchanged. Nothing from the shim or mutant committed. Raw: c3-fail-before.txt, c3-shim-pass-after.txt, c3-mutant.txt, c34-pass-after.txt.
