---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:53:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:53:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the merge-comment near misses and block-form `by` maps are covered in `arm_pass` and `lint_leases`, and `arm-pass.sh` reads them right, merged to main as `f1aa0a3a` and `c15f723f` (reviewed as `3d7f2988` and `3d394b3d`, the same changes before clean rebases).**

- **What changed**: `row()` in `skills/watch/scripts/arm-pass.sh` reads `session` and `name` from a block-form `by` map as one value each; cases in `tests/smoke.sh` `sec_arm_pass` and `sec_lint_leases`. Built together with [arm-pass reads the wrong session from a block-form by map, so it disagrees with lint-leases on a merge comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed717d37-4525-436b-ab5a-f8c6b7ab6f61).
- **Fail-before**: on the earlier script `arm_pass` passed 39 and stopped at "want arm and no unstaked for a merge or healer comment card"; `lint_leases` was green at 14. After: `arm_pass` 50 passed, and the prefix and case-fold mutants are red in both sections ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471/de279427-f626-4c01-ae49-e07d7ff0500a), APPROVE).
- **Gate**: full smoke on `1bab7b12`, the head of the five stacked cards, six groups in parallel: all six exit 0 (79, 134, 106, 167, 68 and 18 passed; 572 in all, 0 `not ok`). Main then moved by one board-only commit; the stack was rebased onto it with no difference outside `Boards/` and merged by fast-forward.
- **Left open**: `lint-leases.sh` lacks the quoted-first read, so a few hand-written shapes differ between the two scripts; 7 of 33 flow shapes read differently from before, mostly now as YAML reads them, accepted by the lead; filed in [lint-leases and arm-pass read session and name differently in a few hand-written shapes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9).
