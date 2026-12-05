---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:35:08Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T16:35:08Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
ask:
  for: anyone
  options:
    - {label: A, text: "Skip board-only pushes and cancel superseded runs on a branch"}
    - {label: B, text: "Leave the workflow as it is"}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should the hosted test workflow skip board-only pushes and cancel superseded runs?

Why now: the scoped rule leans on the full run on main, and that queue is hours behind.
If no answer: the workflow stays as it is. The rest of the card is still built.
Context: the counsel comment above. Nothing restated.
