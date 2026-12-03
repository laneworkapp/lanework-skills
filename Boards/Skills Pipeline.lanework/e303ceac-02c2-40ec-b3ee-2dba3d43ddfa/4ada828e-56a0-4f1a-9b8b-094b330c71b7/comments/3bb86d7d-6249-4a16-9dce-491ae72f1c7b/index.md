---
schema: 1
kind: comment
created:  {at: 2026-10-25T16:21:16Z, by: {name: shaper, kind: agent, model: sonnet, session: "board dispatch"}}
modified: {at: 2026-10-25T16:21:16Z, by: {name: shaper, kind: agent, model: sonnet, session: "board dispatch"}}
ask:
  for: rzen
  options:
    - {label: A, text: "Yes, every lane except Done."}
    - {label: B, text: "No, every lane including Done."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should the arming sweep for owner comments skip Done?

Why now: old unanswered comments in Done would spawn a handler each at the first arm.
If no answer: blocked. Recommended: A.
Context: body ▸ Open calls, [4ada828e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4ada828e-56a0-4f1a-9b8b-094b330c71b7).
