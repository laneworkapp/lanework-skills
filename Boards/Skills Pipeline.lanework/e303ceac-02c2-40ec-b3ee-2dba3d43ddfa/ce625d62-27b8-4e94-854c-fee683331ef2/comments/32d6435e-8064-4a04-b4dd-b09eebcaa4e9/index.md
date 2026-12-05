---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the shell readers take CRLF, spaced and quoted keys and the last `cite-as` as `read-board` does, and two scripts refuse a CRLF file, merged to main as `1c4af393`, `5dcd7c83`, `890e23b4` (reviewed as `6df3d390`, `c22ca0d9`, `0a308072`).**

- **What changed**: `lib.sh`, `read-board.sh`, `resolve-ticket.sh`, `settle-question.sh`, docs and smoke cases.
- **Evidence**: Six sections red against the earlier code, green after; 44 plain boards print identically.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2/2083cb37-feed-4424-8570-6c0f9751c2fa).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: [restamps still miss spaced keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195); [small review leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477). No changelog entry yet; it is written at release.
