---
schema: 1
kind: comment
created:  {at: 2026-11-23T16:44:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-23T16:44:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "Relations only. The app and the frontier list show them."}
    - {label: B, text: "Relations plus a body copy. Only relations count, and the copy can go stale."}
    - {label: C, text: "Both count. Removing one in the app no longer unblocks."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should a plan ticket keep its dependencies in the body as well as in relations?

Why now: the template and both readers wait on it.
If no answer: A, at the build.
Context: body ▸ Open calls.
