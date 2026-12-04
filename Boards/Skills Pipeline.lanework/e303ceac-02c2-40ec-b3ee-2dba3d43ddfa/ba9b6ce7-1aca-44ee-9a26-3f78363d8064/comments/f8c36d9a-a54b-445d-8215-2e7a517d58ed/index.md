---
schema: 1
kind: comment
created:  {at: 2026-12-04T15:00:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T15:00:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: union_labels re-stamps, folds duplicates and keeps unreadable entries at the tail; label-card drops compact_fm**

- **Scope**: `lib.sh` `union_labels`, `label-card.sh`, the labels line in `writes.md`, cases in `sec_board_writes`
- **Verify**: new cases red on main, green after, including a position-shift case; `--only board_writes`; full smoke before merge
- **Where**: branch `card/union-labels`, worktree `.claude/worktrees/union-labels`
