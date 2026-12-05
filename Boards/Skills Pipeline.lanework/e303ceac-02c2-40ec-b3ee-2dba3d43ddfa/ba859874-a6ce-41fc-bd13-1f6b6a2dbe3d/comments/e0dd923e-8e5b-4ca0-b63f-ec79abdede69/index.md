---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: a question removed by the later edit is no longer reported as the later ask being kept, merged to main as `9d5fc8f3` (reviewed as `2c8ab2e1`).**

- **What changed**: `skills/merge/scripts/lanework-merge.py`, `tests/merge-case.sh`.
- **Evidence**: Red before in merge, rebase and no-driver modes, green after.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba859874-a6ce-41fc-bd13-1f6b6a2dbe3d/e2ada24c-114e-4d88-94da-5cae5cb71bc8).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: nothing. No changelog entry yet; it is written at release.
