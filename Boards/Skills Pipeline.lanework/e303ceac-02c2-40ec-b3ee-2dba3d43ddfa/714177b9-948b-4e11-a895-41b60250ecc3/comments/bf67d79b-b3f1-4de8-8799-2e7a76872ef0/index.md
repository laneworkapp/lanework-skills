---
schema: 1
kind: comment
created:  {at: 2026-11-14T21:58:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "Yes, skills first, as a trial."}
    - {label: B, text: "No, change the guide first."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should the skills let agents clear `waiting` now, before the guide says so?

Why now: it decides what this card proposes.
If no answer: blocked. The card stays in Shaping.
Context: the comment above.
