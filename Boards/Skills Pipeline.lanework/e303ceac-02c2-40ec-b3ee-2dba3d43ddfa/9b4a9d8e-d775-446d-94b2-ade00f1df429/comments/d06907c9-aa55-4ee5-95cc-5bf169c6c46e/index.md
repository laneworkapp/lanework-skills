---
schema: 1
kind: comment
created:  {at: 2026-12-04T14:58:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the watch rules say item 2 yields a lane's own `index.md` to item 9, merged to main as `e4e195dd`.**

- **What changed**: `skills/watch/references/events.md` and its README Sizes row.
- **Fail-before**: `tests/check-sizes.sh` went red at `events.md: README says 657, wc -w says 688`, then 61 rows, 0 wrong; `arm_pass,label_kinds` 68 passed, `lane_actors` 26, `watch` 11 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9b4a9d8e-d775-446d-94b2-ade00f1df429/b66441f9-128b-405d-a1df-f1612ec5dc6a), APPROVE).
- **Gate**: full smoke on `b0e64bf7`, six groups in parallel. Five exit 0 with 76, 129, 102, 155 and 18 passed, 0 `not ok`. The sixth stopped in `commit_board` at `commit-board did not wait on a live lock`, a section this branch does not touch; that group run alone on the same head: 68 passed, exit 0 ([filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48)). Main then moved by a board commit only; the rebased head `e4e195dd` has an empty non-board diff against `b0e64bf7`.
- **Left open**: nothing.
