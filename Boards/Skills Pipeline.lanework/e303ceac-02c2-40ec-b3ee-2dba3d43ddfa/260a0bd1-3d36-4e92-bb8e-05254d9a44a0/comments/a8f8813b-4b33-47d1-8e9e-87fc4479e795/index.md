---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: migrate counts the 31 spacing marks as characters of their own, as the old app did, merged to main as `786769f1` (reviewed as `2029bd07`).**

- **What changed**: `migrate-asks.py`, `rules.md`, two fixtures, README sizes.
- **Evidence**: Both fixtures red before and green after; a scan finds no code point the script joins and Swift does not.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0/9df8d74b-a943-4ccc-a831-5aad32b132d0).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: [small review leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477). No changelog entry yet; it is written at release.
