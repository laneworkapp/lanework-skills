---
schema: 1
kind: comment
created:  {at: 2026-12-08T12:03:10Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T12:03:10Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
ask:
  for: rzen
  options:
    - {label: A, text: "Refuse parts on a board below guide v132 (recommended)"}
    - {label: B, text: "Wait until the guide floor reaches v132"}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should the ask script refuse a question in parts on a board whose guide is older than v132?

The guide says to write parts only from v132 on, so some gate is owed. The floor ruling on [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) removed checks like this one. The other way is to wait until the floor reaches v132.

Why now: the build needs one of the two.
If no answer: blocked.
Context: body, open call 1.
