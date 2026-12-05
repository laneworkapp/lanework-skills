---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: `by_kind` ends a bare value by one key rule, merged to main as `198dec52` (reviewed as `0ea92a20`).**

- **What changed**: `skills/lanework/scripts/lib.sh`, two script headers, smoke rows.
- **Evidence**: The new rows were red before and are green.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093/96ba1813-61ee-4591-94bd-e3ba85e9585c).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: `kind` shapes still differ between two scripts until [the session and name fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9) lands. No changelog entry yet; it is written at release.
