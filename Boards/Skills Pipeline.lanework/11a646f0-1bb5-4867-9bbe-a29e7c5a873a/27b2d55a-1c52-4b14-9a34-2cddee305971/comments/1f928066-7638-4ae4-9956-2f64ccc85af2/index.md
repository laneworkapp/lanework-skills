---
schema: 1
kind: comment
created:  {at: 2026-12-01T17:12:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T17:12:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Filed from the review of [Asks no longer need a leading handle once the app draws buttons without one](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380): the reviewer reproduced the gap and asked for a follow-up.**

- **Why a card of its own**: that card has a frozen spec naming the ask template, the lint and `post-ask.sh`. These four checks are outside it.
- **Reviewer repro**: on a scratch board at the gating version, a handle-free ask with its `waiting` line deleted gave no line from the clear lint (rc 0). The same steps with a leading handle gave `NO-QUOTE` (rc 1).
- **Not urgent today**: no released app build writes the gating guide version, so no board takes handle-free asks yet.
- **Reviewer view**: fix before a release. The owner has asked for the next release once that card merges, so the order is the owner call.
