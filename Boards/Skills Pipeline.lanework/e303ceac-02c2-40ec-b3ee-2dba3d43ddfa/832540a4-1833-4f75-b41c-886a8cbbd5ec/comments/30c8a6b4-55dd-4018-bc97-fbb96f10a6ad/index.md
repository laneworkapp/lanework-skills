---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:01:35Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T12:01:35Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence (fixer), commit 5960d4e2 on card/batch-2. Measured. FAIL-BEFORE: a stub git that refuses merge, old tests/merge-case.sh nodriver: stops at the control with "no conflict marker without the driver" and no merge output (card1-fail-before.txt). PASS-AFTER with the same stub: "stub: merge refused" then "the merge did not stop on a conflict: no CONFLICT in its output", stopping at the merge (card1-pass-after-stub.txt). Real git: merge, rebase and nodriver modes each exit 0 (card1-merge/rebase/nodriver.txt). Load: nodriver 20 of 20 green while a loop of 6 merge plus 6 rebase runs went beside it (card1-load-1..20.txt). The cause of the earlier stop is not shown: no run stopped, so the card ends with the better failure output only, as it said it might. Raw files under the fixer scratch build/batch-2 dir.
