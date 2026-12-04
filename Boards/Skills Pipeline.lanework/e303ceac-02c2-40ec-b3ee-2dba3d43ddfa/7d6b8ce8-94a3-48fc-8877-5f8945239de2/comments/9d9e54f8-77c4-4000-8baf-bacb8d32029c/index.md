---
schema: 1
kind: comment
created:  {at: 2026-12-04T14:58:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the README no longer carries hand-kept measurement dates, merged to main as `de1378c9` (branch head `e4e195dd`).**

- **What changed**: `README.md` § Sizes: the dated line is gone.
- **Fail-before**: `grep 2026- README.md` hit line 45 before and nothing after; `tests/check-sizes.sh`: 61 rows, 0 wrong ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7d6b8ce8-94a3-48fc-8877-5f8945239de2/9cb6f978-74ce-45ee-8788-81bce21a6073), APPROVE).
- **Gate**: full smoke on `b0e64bf7`, six groups in parallel. Five exit 0 with 76, 129, 102, 155 and 18 passed, 0 `not ok`. The sixth stopped in `commit_board` at `commit-board did not wait on a live lock`, a section this branch does not touch; that group run alone on the same head: 68 passed, exit 0 ([filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48)). Main then moved by a board commit only; the rebased head `e4e195dd` has an empty non-board diff against `b0e64bf7`.
- **Left open**: nothing.
