---
schema: 1
kind: comment
created:  {at: 2026-12-04T14:58:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: watch item 9 links the lease rule, names the guide with its board prefix and counts the pair once, merged to main as `e4e195dd`.**

- **What changed**: `skills/watch/references/events.md` and its README Sizes row.
- **Fail-before**: `tests/check-sizes.sh` went red at `events.md: README says 657, wc -w says 688`, then 61 rows, 0 wrong; `arm_pass,label_kinds` 68 passed, `lane_actors` 26, `watch` 11 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe5f4c27-2458-4a92-91be-22e734edcba3/04a8ac13-5492-4bf4-8c6a-ca173376044c), APPROVE).
- **Gate**: full smoke on `b0e64bf7`, six groups in parallel. Five exit 0 with 76, 129, 102, 155 and 18 passed, 0 `not ok`. The sixth stopped in `commit_board` at `commit-board did not wait on a live lock`, a section this branch does not touch; that group run alone on the same head: 68 passed, exit 0 ([filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48)). Main then moved by a board commit only; the rebased head `e4e195dd` has an empty non-board diff against `b0e64bf7`.
- **Left open**: nothing.
