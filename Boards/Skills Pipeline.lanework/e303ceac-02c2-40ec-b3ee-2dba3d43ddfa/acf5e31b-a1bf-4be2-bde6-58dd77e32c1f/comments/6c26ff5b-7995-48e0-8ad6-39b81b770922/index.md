---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:30:18Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:30:18Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Fixer evidence: fix built and verified in scoped sections.**

- **FAIL-BEFORE** at the merge-base, new cases against unchanged source: `plan` failed at "resolve/unblock wrong" (the resolved ticket lost `waiting`), `board_writes` failed at "--clear-waiting: want exit 2 and nothing written, got 0", `lease` failed at "plan resolve did not release" (P5, waiting dropped).
- **PASS-AFTER** with the fix: `plan` 19 passed, `board_writes` 28 passed, `lease` P5 case ok (case 56 of the section; run reached case 57 clean when this was written).
- **Docs**: `check-sizes.sh` 61 rows, 0 wrong (README writing.md 2,320, work 8,955, total 8,955); `check-refs.sh` 288 references, 0 missing.
- Raw runs kept outside the repo under the lead's scratchpad for this card; full smoke is the lead's gate.
