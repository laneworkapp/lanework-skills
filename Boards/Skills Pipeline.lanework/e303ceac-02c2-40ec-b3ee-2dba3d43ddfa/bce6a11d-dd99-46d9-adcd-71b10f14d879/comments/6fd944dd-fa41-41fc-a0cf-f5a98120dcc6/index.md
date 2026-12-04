---
schema: 1
kind: comment
created:  {at: 2026-12-04T14:58:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the two dead none guards in the lint-ask smoke loops are gone, merged to main as `1671ce6d` (branch head `e4e195dd`).**

- **What changed**: `tests/smoke.sh`, `sec_lint_ask`.
- **Fail-before**: guarded `mkguide` lines 2 before, 0 after; `--only lint_ask` 17 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bce6a11d-dd99-46d9-adcd-71b10f14d879/85c4de44-219e-4689-8148-9b5de255b78a), APPROVE).
- **Gate**: full smoke on `b0e64bf7`, six groups in parallel. Five exit 0 with 76, 129, 102, 155 and 18 passed, 0 `not ok`. The sixth stopped in `commit_board` at `commit-board did not wait on a live lock`, a section this branch does not touch; that group run alone on the same head: 68 passed, exit 0 ([filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48)). Main then moved by a board commit only; the rebased head `e4e195dd` has an empty non-board diff against `b0e64bf7`.
- **Left open**: nothing.
