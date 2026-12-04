---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:36:23Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:36:23Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the merge fails a board only on a retired key that neither side's commit had, merged to main as `e2ac5268` (reviewed as `3f5aa407`, the same change before a clean rebase).**

- **What changed**: `skills/merge/scripts/lanework-merge.py`, `skills/merge/references/rules.md`, README sizes; a `retired` mode in `tests/merge-case.sh`, run from `tests/smoke.sh` `sec_merge`.
- **Fail-before**: on the earlier script the `retired` mode exited 1 with "untouched: merge-board.sh exit 1 on retired keys already on both sides, want 0". After: all 16 `merge-case.sh` modes exit 0, `merge` 20 passed, check-refs 288 with 0 missing, check-sizes 61 rows with 0 wrong ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d8b23f7-5822-42c1-83cd-1953fbddd775/964150ea-e52f-4ead-909c-2fd14ceb1f3a), APPROVE).
- **Gate**: full smoke on `1273b9bc`, the head of the four stacked cards, six groups in parallel: all six exit 0 (78, 133, 105, 166, 68 and 18 passed; 568 in all, 0 `not ok`). Main had not moved, so the stack merged by fast-forward as gated.
- **Left open**: the report names retired keys by count only, which meets the body's Report bullet. The count check uses a max rule, so each side adding a different kindless label to one card fails the merge; filed with two test gaps as [The merge fails a board when each side adds a different kindless label to one card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7).
