---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:49:11Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:49:11Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence (fixer), branch `card/read-last` at a8084182**

- **FAIL-BEFORE** (measured, merge-base source 3d394b3d + new block): `bash tests/smoke.sh --only arm_pass` stops at the new read-board case, printing the first of each (`20 first`, `Q1: Cited`, `Folded one and more`, order 10 before 20). Raw: scratchpad `build/read-last/before.txt`.
- **PASS-AFTER** (measured): `arm_pass` 53 passed, 0 failed (3 new cases: read-board last-wins, arm-pass order matches read-board, `fm_last`/`fm_title`/`card_ref`; the 1200-card timing case and every existing read-board case pass unchanged). Also green: founding 16, lease 65, cite_as 10, watch 11, static 6, versions 5. `check-refs.sh` 290 references 0 missing; `check-sizes.sh` 61 rows 0 wrong. Raw: `build/read-last/after-*.txt`.
- **Not run**: the full smoke (the lead's gate).
