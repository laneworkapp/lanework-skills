---
schema: 1
kind: comment
created:  {at: 2026-11-28T23:41:26Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T23:41:26Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: build as shaped: the merge pass places a card that git finished into a deleted lane**

- **Plan**: one fixer in a worktree on branch `lane-added`, then an independent review, then the full gate on merged main.
- **Settled by the body**: placement by `gone_home` after git finishes, one helper shared with `restore_deleted`, the "Left on disk" report sentence with exit 0, a hand-made file at a trash path kept beside, the emptied lane folder removed, a new `laneadd` test mode.
- **Order**: taken ahead of 675df1a2, which is parked on an app build.
- **Tests**: throwaway repos only.
