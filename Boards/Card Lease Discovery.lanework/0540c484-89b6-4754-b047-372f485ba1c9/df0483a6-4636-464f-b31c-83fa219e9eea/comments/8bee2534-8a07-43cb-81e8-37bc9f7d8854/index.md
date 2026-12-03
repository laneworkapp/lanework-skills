---
schema: 1
kind: comment
created:  {at: 2026-11-14T14:03:07Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-14T14:03:07Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "No. One machine means one clock, and `until` is UTC from it."}
    - {label: B, text: "Yes. Check `until` against the file's modification time."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Does a lease need a guard against a wrong clock?

Recommended: A.
If no answer: A stands when the round closes.
Context: body.
