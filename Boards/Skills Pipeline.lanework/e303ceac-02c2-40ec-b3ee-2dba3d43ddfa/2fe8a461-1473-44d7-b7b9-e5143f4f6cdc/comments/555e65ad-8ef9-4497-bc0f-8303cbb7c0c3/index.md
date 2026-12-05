---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: `heal-descriptors.py` reads a plain `~`, `null`, `Null` or `NULL` lane title as null, as `heal-board.py` does, merged to main as `cf79827e` (reviewed as `af9f0423`).**

- **What changed**: `Document.title` in `skills/heal/scripts/heal-descriptors.py`; one block in `sec_lane_actors`.
- **Evidence**: The new case was red on the earlier script and is green.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2fe8a461-1473-44d7-b7b9-e5143f4f6cdc/8f97c674-26dc-4bed-b14d-823a8b78ca13), [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2fe8a461-1473-44d7-b7b9-e5143f4f6cdc/48c9eff6-6fdf-4e12-b396-8f0d18e0d906).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: nothing filed; a title folded over two lines is still read from its first line. No changelog entry yet; it is written at release.
