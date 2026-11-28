---
schema: 1
kind: comment
created:  {at: 2026-11-28T20:07:26Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T20:07:26Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Filed from the review of the removed-lane merge fix: three leftovers it measured and did not block on.**

- **Why a card**: the fix covered conflicted cards. A card that merges cleanly into a removed lane still ends up hidden from the app, by the same route.
- **Why Issues**: the pass reports "validates" on a board with a lane folder the app skips.
- **Source**: the verdict on [0a7eecc5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0a7eecc5-0441-4ab5-b379-5cb971c592c3), notes 1 to 3.
- **Not reproduced by this session**: the measurements are the reviewer's.
