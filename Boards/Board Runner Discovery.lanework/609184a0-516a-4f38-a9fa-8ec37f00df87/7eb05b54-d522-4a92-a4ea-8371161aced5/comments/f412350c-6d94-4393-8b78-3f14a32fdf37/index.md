---
schema: 1
kind: comment
created:  {at: 2026-10-30T13:49:20Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
modified: {at: 2026-10-30T13:49:20Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
ask:
  for: rzen
  options:
    - {label: A, text: "One stdout line per job (card, start, end, cost, exit), the full transcript in a log folder outside the board, and the job's own record comment on the card."}
    - {label: B, text: "A, plus the transcript attached to the card."}
    - {label: C, text: "The stdout line and the card only, no transcript kept."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
What does the owner see of each job?

Recommended: A.
If no answer: A stands when the round closes.
Context: body.
