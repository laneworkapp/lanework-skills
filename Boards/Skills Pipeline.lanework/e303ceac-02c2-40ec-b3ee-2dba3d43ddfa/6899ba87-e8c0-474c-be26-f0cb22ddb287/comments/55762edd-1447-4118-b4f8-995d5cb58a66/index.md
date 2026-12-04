---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:06:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:06:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**PASS-AFTER: `%Fm` snapshot at 4611123b; the two-write case passes, the watch section is green three runs running.**

- **Gate (scoped)**: `bash tests/smoke.sh --only watch`: `smoke: 10 passed (sections: watch)` in each of 3 runs (after1..3.log); before the fix the same command failed at the new case with 1 `CHANGED` line where 2 were expected (2 runs).
- **Docs**: `check-refs.sh` 282 references, 0 missing; `check-sizes.sh` 61 rows, 0 wrong. No other `%m %z` snapshot text under skills/ or tests/.
- **Changed**: `snap()` format and the header sentence in `skills/watch/scripts/watch-boards.sh`; one test block in `sec_watch`, `tests/smoke.sh`. No new section.
- **Not run**: the full smoke (the lead's gate). The test depends on timing (about 0.4 s margin, as the card's Risks say): 5 runs, 5 consistent results.
