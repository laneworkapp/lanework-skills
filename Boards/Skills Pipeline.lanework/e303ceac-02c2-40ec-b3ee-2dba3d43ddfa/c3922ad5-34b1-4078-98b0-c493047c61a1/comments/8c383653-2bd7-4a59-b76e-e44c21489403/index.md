---
schema: 1
kind: comment
created:  {at: 2026-12-05T13:53:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T13:53:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: built as one change with [the shaper role card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9), merged to main as `3a293da7`.**

- **Done when**: `counsel.md` § Check says when a proposal goes back, what counsel returns, the rounds, when there is no check and when that counsel stops; `counsel-record.md` has the Check shape and the prompt points at it; `team.md` has no undefined row; smoke passes; the guide read is in the verdicts.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1/ed229ea7-6e5f-49bf-881e-73193a6d5c05) on `c73298bb`.
- **Gate**: full smoke on `c73298bb`, six groups in parallel: all exit 0 (79, 134, 106, 172, 68 and 18 passed; 577 in all, 0 `not ok`). Main then moved by board commits only; the branch was rebased with no difference outside the board and fast-forwarded. The run started with 48% memory free, under the usual line, with no other heavy build running.
- **Left open**: in the shaper card's closing record.
