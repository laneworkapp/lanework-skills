---
schema: 1
kind: comment
created:  {at: 2026-11-20T13:54:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "Yes. Hold 0.9.0 until item 1 is built and merged."}
    - {label: B, text: "No. Cut 0.9.0 now and ship the fix as 0.9.1."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should 0.9.0 wait for the fix to the staged-work loss in commit-board.sh?

Why now: it decides which release this card rides.
If no answer: the card stays in Shaping and 0.9.0 is not held.
Context: body ▸ Open calls.
