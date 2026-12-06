---
schema: 1
kind: comment
in-reply-to: 363cff70-9558-4b7f-a8cf-65e1fc972aba
created:  {at: 2026-12-06T01:51:27Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:51:27Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Every point of the check is in the body: the card now also merges a trashed lane as a lane.**

- **Decided**: one lane test for `cmd_resolve` and `merge_bytes`; the `others` loop's two faults are left to the new card, linked in Risks.
- **Accepted limitation**: `merge_bytes` sees contents, not which side held the item live, so "a side in a lane is a card" binds in `cmd_resolve` only. It matters only where such a copy carries a wrong `kind: lane`.
