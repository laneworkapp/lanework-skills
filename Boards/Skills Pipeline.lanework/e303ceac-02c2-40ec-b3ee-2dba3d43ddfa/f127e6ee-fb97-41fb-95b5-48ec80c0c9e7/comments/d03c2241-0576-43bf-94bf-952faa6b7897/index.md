---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: a merge no longer fails the board when each side adds a different old-style label, merged to main as `b253f64f` (reviewed as `e1185669`).**

- **What changed**: The retired-key bound is now ours plus theirs; an unreadable side is named on stderr. `lanework-merge.py`, `rules.md`, `docs/scripts/merge.md`, `tests/merge-case.sh`.
- **Evidence**: Red before on two merge shapes; the over-count controls fail under mutation.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7/61968ba2-7113-48d1-8b4d-4d41fbdcf7da).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: [small review leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477). No changelog entry yet; it is written at release.
