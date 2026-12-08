---
schema: 1
kind: comment
created:  {at: 2026-12-07T19:59:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T19:59:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part 3's discovery batch is merged and pushed: `settle-question.sh` reads through the shared reader, `bbada8fd` on `main`.**

- **Behaviour**: an unreadable card, comment or comments folder is now refused by name; before, it could settle the card.
- **Review**: approved at `c8e830d4`.
- **Runs**: no single full run. 20 sections 431 passed on `c8e830d4`; the rest plus `static` and `discovery`, 260 passed on `ebc4441b`. GitHub's full run on `bbada8fd` is queued.
- **Open, not blocking**: the Add Context check reads outside the thread snapshot (safe only because a later copy fails); no case covers a comment folder vanishing mid-read.
- **Next**: the `work` batch, then `watch` and `read-board.sh`, then the merge driver and the static check.
