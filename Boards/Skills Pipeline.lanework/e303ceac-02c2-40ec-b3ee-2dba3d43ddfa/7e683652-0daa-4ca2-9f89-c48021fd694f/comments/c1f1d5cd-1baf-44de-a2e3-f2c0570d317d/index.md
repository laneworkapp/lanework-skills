---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: a labels write keeps the comments in the list, and an add matching only an unreadable entry is refused, merged to main as `50e0558a` (reviewed as `face3ebf`).**

- **What changed**: `union_labels` in `lib.sh`, `writes.md`, docs and smoke cases.
- **Evidence**: Five comments lost and six refusals exiting 0 before; green after. Same labels read on 2,065 real cards.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f/c90c6115-3ffa-494f-9b09-5a5af100a1d5).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: [a hash inside a flow label gives a traceback](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70). No changelog entry yet; it is written at release.
