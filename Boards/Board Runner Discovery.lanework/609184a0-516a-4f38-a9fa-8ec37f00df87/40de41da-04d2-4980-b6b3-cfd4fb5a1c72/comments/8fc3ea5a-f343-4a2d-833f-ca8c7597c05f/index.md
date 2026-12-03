---
schema: 1
kind: comment
created:  {at: 2026-10-30T13:49:18Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
modified: {at: 2026-10-30T13:49:18Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
ask:
  for: rzen
  options:
    - {label: A, text: "The Pipeline lane actors table, matched by lane title, as `watch` and `dispatch` read lanes today."}
    - {label: B, text: "A runner-only key in each lane's frontmatter, such as `runner: {on_enter: shape}`."}
    - {label: C, text: "A small model job reads the lane bodies on each event."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
With no model in the loop, how does the runner know what a lane asks of it?

Recommended: A.
If no answer: A stands when the round closes.
Context: body.
