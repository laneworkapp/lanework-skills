---
schema: 1
kind: comment
created:  {at: 2026-12-08T12:09:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T12:09:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**PLAN: one added sentence in the Approved lane template, the released body added to the heal's older forms, three smoke cases.**

- **Sentence**: "A card with an open call the owner has not ruled is asked on, not built." It goes after the second sentence; the first two and "The spec is frozen" stay byte for byte. It matches the limit in the Approved row of `board-kinds.md`.
- **Heal**: the v0.15.0 body is appended to `OLD_BODIES["pipeline"]["Approved"]` in the same commit. The existing entries stay as they are.
- **Fail before**: the new smoke case failed on the unchanged source: a founded board's Approved body does not carry the sentence (`tests/smoke.sh --only lane_actors`, exit 1).
- **Not shown**: a manual heal run on a hand-built board with the released body was refused by the worktree isolation check and was not retried. On unchanged source that body equals the template, so the heal sees it as current: reasoned, not run.
- **Scenario 08**: the 8 runs before the change are running on the unchanged `skills/`.
