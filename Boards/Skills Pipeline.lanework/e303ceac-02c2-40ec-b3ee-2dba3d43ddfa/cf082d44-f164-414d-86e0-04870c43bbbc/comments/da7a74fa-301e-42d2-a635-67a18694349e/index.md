---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:19:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T17:19:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: one `scalar_text` decoder in lib.sh replaces `strip_quotes`, so a lane or card title written with escapes or single quotes is found and printed by its real text**

- **Scope**: `lib.sh` `scalar_text` with `lane_by_title`, `card_ref` and `next_cite`; `read-board.sh` `title_of`; the rename in the other callers; cases in `tests/smoke.sh` `sec_founding`
- **Verify**: the body's four-lane cases red before, green after; the touched sections; full smoke before merge
- **Where**: branch `card/scalar-text`, worktree `.claude/worktrees/scalar-text`
