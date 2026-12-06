---
schema: 1
kind: comment
in-reply-to: a5bc0fdc-8a83-4628-acac-72bf54b5cf0f
created:  {at: 2026-12-06T16:23:17Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-06T16:23:17Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**In plain terms:** agents keep finding small faults and filing a card for each. Approved already holds 41 cards, so new findings pile up faster than anyone builds them.

The cap is a stop sign for the hunts, the audits and sweeps that go looking for faults. While too many cards sit in Approved, no new hunt starts. This question is what the cap counts and how high it is.

- **A, Approved alone at 10 (recommended)**: count only cards you have approved and nobody has built. One number, and `read-board.sh` already prints it.
- **B, Approved plus Active at 10**: also count work being built right now. A busier board hits the cap sooner.
- **C, another number**: name it in a reply.

With no answer, A applies. Today the count is 41, so any of these options stops new hunts until the queue is built down.
