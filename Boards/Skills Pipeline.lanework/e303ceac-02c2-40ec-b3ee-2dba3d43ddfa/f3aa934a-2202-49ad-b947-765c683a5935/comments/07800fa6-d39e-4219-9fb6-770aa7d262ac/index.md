---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:53:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:53:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the merge comment for a lost `ask` names both stamps like the body-loss line, and the rules state the tie, merged to main as `1a0c3f59` and `c3757f0b` (reviewed as `5f080c1d` and `35768e13`, the same changes before clean rebases).**

- **What changed**: the lost-ask line in `skills/merge/scripts/lanework-merge.py`; the ask row in `skills/merge/references/rules.md`; `README.md` Sizes; cases in `tests/merge-case.sh`.
- **Fail-before**: on the earlier script the merge, rebase and nodriver modes exit 1 with "ask: the earlier key is not in the merge comment"; the reviewer made the equal-stamp row red on its own with two mutants ("ask, equal stamps: ours must stay whole"). After: `merge` 20 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f3aa934a-2202-49ad-b947-765c683a5935/2197c4c2-19d5-4721-bd6e-1854d36383bf), APPROVE).
- **Gate**: full smoke on `1bab7b12`, the head of the five stacked cards, six groups in parallel: all six exit 0 (79, 134, 106, 167, 68 and 18 passed; 572 in all, 0 `not ok`). Main then moved by one board-only commit; the stack was rebased onto it with no difference outside `Boards/` and merged by fast-forward.
- **Left open**: the line says "kept the later ask" even when the later edit removed the ask; filed in [The lost-ask merge line says the later ask was kept when the later edit removed it](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba859874-a6ce-41fc-bd13-1f6b6a2dbe3d).
