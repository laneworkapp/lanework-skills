---
schema: 1
kind: comment
created:  {at: 2026-12-07T17:00:09Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T17:00:09Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The discovery batch is half done and not mergeable: one edit to `skills/lanework/scripts/lib.sh` was refused.**

- **Refused**: the worktree-isolation guard, "too complex to verify that it stays inside the worktree", on one compound command that wrote and ran a script to add two readers. Nothing in it ran, and no other route was tried.
- **Done**: `settle-question.sh` restamp and board-index check moved to the shared reader (`22e74665`, worker branch, not pushed).
- **Still broken, covered by a deliberately failing test**: `settle-question.sh` can settle a card whose comments it cannot read, can count an agent's or a `Recap:` click as the owner's answer when a name holds `kind: agent`, and can reply to the wrong ask.
- **Runs**: `discovery` fails on those 7 cases only; the other 17 scoped sections, 280 passed.
