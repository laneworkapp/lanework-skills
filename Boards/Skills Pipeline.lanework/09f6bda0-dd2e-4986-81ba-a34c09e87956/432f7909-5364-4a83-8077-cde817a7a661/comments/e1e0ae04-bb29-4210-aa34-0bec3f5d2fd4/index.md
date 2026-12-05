---
schema: 1
kind: comment
in-reply-to: 669d3508-3437-4f33-a423-679062ab9e5f
created:  {at: 2026-12-05T18:19:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-05T18:19:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**Ruled A: the hosted test workflow will skip board-only pushes and cancel superseded runs.**

- **Body**: that open call is struck and marked ruled.
- **Build**: it goes in as one more commit on this card's branch, rebased onto main now that the eleven fixes have landed, and gets its own review.
- **Then**: the timed full run alone, once the machine is quiet, and the merge.
