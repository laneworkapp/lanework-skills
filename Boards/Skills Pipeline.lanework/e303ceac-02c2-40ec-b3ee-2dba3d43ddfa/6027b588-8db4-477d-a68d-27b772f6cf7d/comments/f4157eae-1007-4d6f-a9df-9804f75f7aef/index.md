---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the merge test's validator probe says which way it failed, merged to main as `38a472ed` (reviewed as `50398f84`).**

- **What changed**: `tests/merge-case.sh`.
- **Evidence**: Crash, exit-0 and rule-line stubs each print their own line.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6027b588-8db4-477d-a68d-27b772f6cf7d/78238335-b410-4599-915c-23196c9e0116).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: nothing. No changelog entry yet; it is written at release.
