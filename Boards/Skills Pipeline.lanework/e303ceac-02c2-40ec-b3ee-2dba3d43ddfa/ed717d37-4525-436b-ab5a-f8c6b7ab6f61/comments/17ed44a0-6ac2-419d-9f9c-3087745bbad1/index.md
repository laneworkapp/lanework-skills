---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:48:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T18:48:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: `row()` in `arm-pass.sh` reads `session` and `name` from a block-form `by` map as one value each, built in the same branch as the merge-comment smoke cases**

- **Scope**: the session and name reads in `row()` of `skills/watch/scripts/arm-pass.sh` and its header note; the block-form cards in `tests/smoke.sh` `sec_arm_pass` and `sec_lint_leases`
- **Verify**: block-form merge and healer comments red before (the two scripts disagree), green after; flow-form cases unchanged; full smoke before merge
- **Where**: branch `card/merge-session`, worktree `.claude/worktrees/merge-session`, shared with the paired card, which keeps the Files and Done-when for both
