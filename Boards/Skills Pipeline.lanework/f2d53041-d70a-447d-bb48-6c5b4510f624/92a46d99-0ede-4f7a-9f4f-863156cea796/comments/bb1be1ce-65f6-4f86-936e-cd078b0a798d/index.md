---
schema: 1
kind: comment
created:  {at: 2026-12-07T11:58:17Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:58:17Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped, check round 1 folded in: build, no open calls.**

- **Changed**: Files names `docs/scripts/lanework.md` (its Refused list) for `raw-control`; the `skills/lanework/references/` row is gone.
- **Changed**: Done when's third line is bounded to every `.md` under `tests/fixtures`, new fixture included; Verification now runs it.
- **Evidence**: all 361 current fixtures through `frontmatter.py values` give no traceback.
