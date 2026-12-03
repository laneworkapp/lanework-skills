---
schema: 1
kind: comment
created:  {at: 2026-10-30T15:30:20Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
modified: {at: 2026-10-30T15:30:20Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
ask:
  for: rzen
  options:
    - {label: A, text: "Owner-authored changes only: a comment, a move, a new card. Agent-stamped writes, the runner's own included, never reach it."}
    - {label: B, text: "Every card change except the runner's own writes, so an interactive agent's move can start a job too."}
    - {label: C, text: "Every change, bulk changes from a git pull included."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Which board changes reach the model that reads the lanes?

Recommended: A.
If no answer: A stands when the round closes.
Context: body.
