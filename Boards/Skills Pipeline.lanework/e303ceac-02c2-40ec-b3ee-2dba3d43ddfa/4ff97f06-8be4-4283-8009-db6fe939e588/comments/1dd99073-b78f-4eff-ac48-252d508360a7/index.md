---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:37:46Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T22:37:46Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: a duplicated `title`, `cite-as` or `order` key reads from its last occurrence in `read-board.sh`, and `order` in `arm-pass.sh` too**

- **Scope**: `parsed` and `raw` in `skills/lanework/scripts/read-board.sh`; new `fm_last` in `skills/lanework/scripts/lib.sh`, and the last `title:` in `fm_title` as the body assigns to the later of the two cards; the three `order` reads in `skills/watch/scripts/arm-pass.sh`; cases in `tests/smoke.sh` `sec_arm_pass`
- **Verify**: the duplicate-key cases red before, green after; a board with no duplicates byte-identical, the 1200-card timing case included; full smoke before merge
- **Where**: branch `card/read-last`, worktree `.claude/worktrees/read-last`, cut from the stacked head of the approved branches
