---
schema: 1
kind: comment
created:  {at: 2026-12-07T11:52:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:52:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: Build, by re-copying the validator's v13 block and the whole vector folder.** Body rewritten.

- **Claims wrong**: 33 vectors are missing, not five (we copied before `parts`). 11 of our rows change `schema-fails`, not 12. None of the nine `parts` codes is covered. `frontmatter.py` holds the copy but runs no ask check.
- **Evidence**: today 24 of 82 vectors fail. With the block swapped in a scratch copy, 82 of 82 pass on Python 3.9 and 3.14.
- **Found**: the swap alone makes the gate accept a raw control character that the reader then raises on. The body adds the refusal.
- **Decided**: writing and answering multi-part questions stays out. It still needs a card.
