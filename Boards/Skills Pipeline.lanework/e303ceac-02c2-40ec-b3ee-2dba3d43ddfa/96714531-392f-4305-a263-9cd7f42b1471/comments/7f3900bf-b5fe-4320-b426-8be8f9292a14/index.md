---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:47:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T18:47:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: near-miss and order cases for the merge-comment exception in both sections, built together with the block-form `by` read in `arm-pass.sh` `row()`**

- **Scope**: `tests/smoke.sh` `sec_arm_pass` and `sec_lint_leases` merge-comment blocks (cards for `merged`, `Merge`, real-then-merge, and the block-form shapes); `row()` in `skills/watch/scripts/arm-pass.sh` reads `session` and `name` as one value each
- **Verify**: the block-form cases red before the `row()` fix; a prefix mutant and a case-fold mutant each red in both sections on a scratch copy; `--only arm_pass,lint_leases` green after; full smoke before merge
- **Where**: branch `card/merge-session`, worktree `.claude/worktrees/merge-session`, one build for this card and its pair, cut from the stacked head of the approved branches
