---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:53:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:53:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: `arm-pass.sh` reads `session` and `name` from a block-form `by` map as one value each, merged to main as `f1aa0a3a` and `c15f723f` (reviewed as `3d7f2988` and `3d394b3d`, the same changes before clean rebases).**

- **What changed**: `row()` in `skills/watch/scripts/arm-pass.sh`; cases in `tests/smoke.sh` `sec_arm_pass` and `sec_lint_leases`. One build with [The merge-comment smoke cases pass on a prefix match and skip the real-then-merge order](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471), whose thread holds the review.
- **Fail-before**: on the earlier script `arm_pass` passed 39 and stopped at "want arm and no unstaked for a merge or healer comment card". After: `arm_pass` 50 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471/de279427-f626-4c01-ae49-e07d7ff0500a), APPROVE).
- **Gate**: full smoke on `1bab7b12`, the head of the five stacked cards, six groups in parallel: all six exit 0 (79, 134, 106, 167, 68 and 18 passed; 572 in all, 0 `not ok`). Main then moved by one board-only commit; the stack was rebased onto it with no difference outside `Boards/` and merged by fast-forward.
- **Left open**: 7 of 33 flow shapes read differently from before although the body asked flow form to stay as it was; the new reads are mostly the YAML ones and the lead accepts them; the remaining gaps are filed in [lint-leases and arm-pass read session and name differently in a few hand-written shapes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9).
