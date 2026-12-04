---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:01:36Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T12:01:36Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence (fixer), commit 788b87a5 on card/batch-2. Measured. FAIL-BEFORE (--only arm_pass at the unchanged script): the python3-hidden case fails with rc 127 and bash "python3: command not found" (card2-fail-before.txt); the library-missing case on the unchanged script ends in a FileNotFoundError traceback naming heal-board.py (run by hand, same file). PASS-AFTER: --only arm_pass, 45 passed, 0 failed, including the two new cases and the existing read-board cases (card2-pass-after.txt). Header exit line now lists python3 or heal-board.py missing. A path that is not a board still exits 1 (existing case, passes).
