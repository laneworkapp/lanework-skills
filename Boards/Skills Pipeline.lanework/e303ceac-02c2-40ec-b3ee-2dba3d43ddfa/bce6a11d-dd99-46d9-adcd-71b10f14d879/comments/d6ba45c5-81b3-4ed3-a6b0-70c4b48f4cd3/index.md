---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:07:58Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:07:58Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (commit 2 of 4): delete the dead [ "$g" = none ] || guard from the two sec_lint_ask loops (g in 120 128; g in 120). Verify: grep count of the two guarded lines 2 before, 0 after; bash -n; smoke --only lint_ask same ok count before and after; other none guards untouched.
