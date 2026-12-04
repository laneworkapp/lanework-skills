---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:03:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:03:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: narrow the doubtful-label skip to labels whose count can differ, and state both conditions in the rules row**

- **Scope**: `migrate-asks.py` `inexact()`, `rules.md`, five fixtures, README sizes
- **Verify**: `label_precomposed_long` red on main, green after; the skip fixtures keep skipping; full smoke before merge
- **Where**: branch `card/migrate-labels`, worktree `.claude/worktrees/migrate-labels`, one pass with the two other migrate cards
