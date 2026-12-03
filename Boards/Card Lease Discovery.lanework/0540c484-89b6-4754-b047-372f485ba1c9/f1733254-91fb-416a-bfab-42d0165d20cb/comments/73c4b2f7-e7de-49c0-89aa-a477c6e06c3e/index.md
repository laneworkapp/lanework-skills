---
schema: 1
kind: comment
created:  {at: 2026-11-14T13:51:06Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-14T13:51:06Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "Write, wait, read back. Renewal catches and records a collision."}
    - {label: B, text: "Take an atomic temp-folder lock, write, drop the lock."}
    - {label: C, text: "Move the card to a lane, then write."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
How should an agent stake a lease on a free card?

Recommended: A, provisionally. B is the fallback if a collision is recorded.
If no answer: A stands when the round closes.
Context: the comment above.
