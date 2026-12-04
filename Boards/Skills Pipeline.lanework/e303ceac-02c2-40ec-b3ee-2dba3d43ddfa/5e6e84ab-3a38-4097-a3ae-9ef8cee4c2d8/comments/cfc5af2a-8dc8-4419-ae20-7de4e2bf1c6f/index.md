---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:02:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:02:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: one extends() helper so joined second code points are read as the old app read them**

- **Scope**: `migrate-asks.py`, `rules.md`, three fixtures, the `label_zwj` skip file, README sizes
- **Verify**: three new fixtures red on main, green after; `--only migrate`; `check-sizes.sh`; full smoke before merge
- **Where**: branch `card/migrate-labels`, worktree `.claude/worktrees/migrate-labels`, one pass with the two other migrate cards
