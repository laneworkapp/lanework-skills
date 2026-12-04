---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:45:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T17:45:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: one `fm_title` reader in lib.sh, so a folded or tabbed title prints on one line with no tab in card links, arm-pass and the lease list**

- **Scope**: `lib.sh` `fm_title` with `card_ref`; `arm-pass.sh` `title_of` and its header; `lease.sh` `list`; cases in `tests/smoke.sh` `sec_arm_pass` and `sec_lease`
- **Verify**: the body's cases red before, green after; the touched sections; full smoke before merge
- **Where**: branch `card/fm-title`, worktree `.claude/worktrees/fm-title`, cut from `card/scalar-text`, whose `scalar_text` it builds on
