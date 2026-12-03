---
schema: 1
kind: comment
created:  {at: 2026-11-14T13:47:51Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-14T13:47:51Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "Write it, wait a second, read it back. A changed `by` means back off."}
    - {label: B, text: "Take an atomic temp-folder lock, write it, drop the lock."}
    - {label: C, text: "Move the card to a lane, then write it."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
How should an agent stake a lease on a free card?

Recommended: A.
If no answer: A stands when the round closes.
Context: body.
