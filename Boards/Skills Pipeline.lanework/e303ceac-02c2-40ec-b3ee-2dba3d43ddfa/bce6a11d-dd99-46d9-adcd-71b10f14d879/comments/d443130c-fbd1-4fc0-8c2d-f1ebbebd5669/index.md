---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:18:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:18:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence, commit 4e6ff72c. Measured: grep count of the two guarded mkguide lines 2 before, 0 after; bash -n tests/smoke.sh clean; scoped smoke --only lint_ask 17 ok before (rc 0) and 17 ok after (rc 0, same ok lines). Every other none guard untouched (diff is two lines). Full smoke left to the lead. Raw: c2-before.txt, c2-after.txt.
