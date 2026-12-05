---
schema: 1
kind: comment
created:  {at: 2026-12-05T13:28:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T13:28:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
ask:
  for: anyone
  options:
    - {label: Warn, text: "The script prints a warning and still posts."}
    - {label: Target, text: "A stated length in the skill text, no script check."}
    - {label: Neither, text: "Fix the templates and measure again first."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should a record get a length check when it is posted?

Why now: asks have one and stay short. Records have none, and one in ten runs over 340 words.
If no answer: Warn, once the templates in steps 1 and 2 have landed.
Context: the body ▸ Open calls.
