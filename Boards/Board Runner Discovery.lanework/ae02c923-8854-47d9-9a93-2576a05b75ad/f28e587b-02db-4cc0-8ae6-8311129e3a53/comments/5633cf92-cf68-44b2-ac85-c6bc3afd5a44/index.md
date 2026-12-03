---
schema: 1
kind: comment
created:  {at: 2026-10-30T15:30:21Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
modified: {at: 2026-10-30T15:30:21Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board runner discovery"}}
ask:
  for: rzen
  options:
    - {label: A, text: "`dontAsk` with an allowlist per job kind, builds adding their worktree and gate commands."}
    - {label: B, text: "Board jobs as in A, build jobs in `bypassPermissions` inside their worktree."}
    - {label: C, text: "`bypassPermissions` for every job."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
What may a job do without asking, given that nobody is there to approve a prompt?

Recommended: A.
If no answer: A stands when the round closes.
Context: body.
