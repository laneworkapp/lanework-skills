---
schema: 1
kind: card
title: "lint-stamps misses a stamp's inner keys in a quoted or spaced spelling"
order: 3072
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T14:58:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:58:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`lint-stamps.sh` reads the inner keys of a stamp (`at`, `by`) only in their plain spelling. A stamp written with a quoted or spaced inner key (`{"at": ...}`, a block `"at":`, or `at :` inside `created`, `modified` or `waiting`) is missed: the board validator passes the card and the script prints nothing for a future time.

Found by the shaper of card e9de9c63, which fixes the outer keys only (the block-line read of the inner keys stays as it is). Reproduced on three throwaway cards.

**Fix**: read the inner keys with `FM_KEY_FN` too, with a red case per spelling; check first whether the app or the heal ever writes such a spelling.
