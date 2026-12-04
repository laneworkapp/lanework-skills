---
schema: 1
kind: comment
created:  {at: 2026-12-04T14:58:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the item 9 watch smoke case probes for a live watcher instead of sleeping 2 s, merged to main as `3ff43b79` (branch head `e4e195dd`).**

- **What changed**: `tests/smoke.sh`, `sec_watch`.
- **Fail-before**: with fswatch delayed 4 s the unchanged case stopped after 10 ok at `item 9: an edit to index.md was not reported`; the fixed case gave 11 passed under the same delay ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/119ea0fe-cd11-4d7d-b79e-9514adaced2f/09c0ebb9-2792-42a6-a494-85434582f6c8), APPROVE).
- **Gate**: full smoke on `b0e64bf7`, six groups in parallel. Five exit 0 with 76, 129, 102, 155 and 18 passed, 0 `not ok`. The sixth stopped in `commit_board` at `commit-board did not wait on a live lock`, a section this branch does not touch; that group run alone on the same head: 68 passed, exit 0 ([filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48)). Main then moved by a board commit only; the rebased head `e4e195dd` has an empty non-board diff against `b0e64bf7`.
- **Left open**: nothing.
