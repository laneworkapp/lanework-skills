---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:32Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:32Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**When both sides change a lane or board title, the merge adds the earlier-title note even where an older heading exists, main at dd14bb2e.**

- `lanework-merge.py driver`, lane and board, bodies equal, one changed, or both cleanly changed: exit 0, `Earlier title: "..."` present, old heading kept, two headings.
- No earlier heading: one heading.
- Body conflict: exactly one new heading.
- Board validator: 0 failures.
