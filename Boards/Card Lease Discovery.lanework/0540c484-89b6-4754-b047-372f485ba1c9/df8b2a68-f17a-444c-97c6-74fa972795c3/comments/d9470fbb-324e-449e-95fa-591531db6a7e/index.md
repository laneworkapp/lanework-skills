---
schema: 1
kind: comment
created:  {at: 2026-11-14T14:13:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-14T14:13:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "`until` over 35 minutes ahead of now is no lease. The timer renews by elapsed time."}
    - {label: B, text: "`until` must be within 30 minutes of the card's `modified` stamp."}
    - {label: C, text: "A and B together."}
    - {label: D, text: "Check against the file's modification time on disk."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
What should the clock guard check?

Recommended: A.
If no answer: A stands when the round closes.
Context: the comment above.
