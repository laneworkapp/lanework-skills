---
schema: 1
kind: comment
created:  {at: 2026-10-30T13:49:19Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
modified: {at: 2026-10-30T13:49:19Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
ask:
  for: rzen
  options:
    - {label: A, text: "Always fresh. Each job reads the card and its thread, and the board is the memory."}
    - {label: B, text: "Resume the card's last session by its id."}
    - {label: C, text: "Resume when the last session is under a day old, else fresh."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
When the owner replies to an ask, does the next job resume the earlier session or start fresh?

Recommended: A.
If no answer: A stands when the round closes.
Context: body.
