---
schema: 1
kind: comment
created:  {at: 2026-11-29T02:00:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T02:00:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**DONE: a card git finishes into a deleted lane is now placed by the merge pass, and the report says what it left.**

- **Merged**: `309e5a5e`, `b4234a6b`, `faa6d72b` on main, pushed. Three rounds: one blocking finding closed in round 2, the review notes taken in round 3.
- **Full gate on merged main**: 6 groups, 32 sections, every group exit 0: 62 / 113 / 82 / 128 / 67 / 17 passed.
- **Review**: approved in round 2. Round 3 was read by the lead, not sent back to the reviewer; each of its four mutations fails the tests.
- **Different from the card**: with no operation in progress the merge comment says only that the lane was deleted; a board whose own `index.md` is gone is left alone; a file already at the new place is dropped when byte-identical, else both are kept and named on every run.
- **Left open**: a plain file where a folder is needed still leaves a card half placed, filed as [6eafb655](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6eafb655-6a68-4997-8a9a-76b7aa9a901d).
- **Changelog**: "Cards added to or moved into a lane someone deleted no longer vanish after a merge: they return to their old lane or the trash."
