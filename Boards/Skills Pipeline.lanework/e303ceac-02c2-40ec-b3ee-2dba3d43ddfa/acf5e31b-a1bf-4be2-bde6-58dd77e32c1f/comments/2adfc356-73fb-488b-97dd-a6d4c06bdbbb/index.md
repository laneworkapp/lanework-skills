---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:15:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T16:15:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: move-card loses --clear-waiting and resolve-ticket stops removing waiting, so only settle-question clears it**

- **Scope**: `move-card.sh`, `resolve-ticket.sh`, the trial's last bullet in `writing.md` § The ask, the three smoke cases that now assert the opposite plus one new case
- **Verify**: the flipped cases red on main, green after; the touched sections; full smoke before merge
- **Where**: branch `card/clear-waiting`, worktree `.claude/worktrees/clear-waiting`
