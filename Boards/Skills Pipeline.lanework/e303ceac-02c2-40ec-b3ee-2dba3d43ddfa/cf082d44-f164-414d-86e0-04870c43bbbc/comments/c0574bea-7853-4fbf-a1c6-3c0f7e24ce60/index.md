---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:36:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:36:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a lane or card whose title is single-quoted, holds escapes or a closing quote is named and printed by its real title, merged to main as `1471c0cc`, `a41c6334` and `d3db8990` (reviewed as `d8053b70`, `467fd1e2` and `81b413a8`, the same changes before clean rebases).**

- **What changed**: `scalar_text` in `skills/lanework/scripts/lib.sh` replaces `strip_quotes` in every caller: `skills/lanework/scripts/lease.sh`, `read-board.sh`, `skills/discovery/scripts/file-question.sh`, `skills/plan/scripts/claim-ticket.sh`, `deps.sh`, `file-ticket.sh`, `frontier.sh`, `resolve-ticket.sh`, `skills/watch/scripts/arm-pass.sh`, `skills/work/scripts/start-card.sh`; cases in `tests/smoke.sh`.
- **Fail-before**: on the earlier scripts `founding` passed 13 and stopped at "lane_by_title [It's single] under C: got [(status 1)]". After: `founding` 16, `arm_pass` 45, `plan` 19, `discovery` 47, `cite_as` 10, `start_card` 18, `watch` 11 and `lease` 64 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc/d88ec518-3940-46d1-a032-dc5258d96d8a), APPROVE).
- **Gate**: full smoke on `1273b9bc`, the head of the four stacked cards, six groups in parallel: all six exit 0 (78, 133, 105, 166, 68 and 18 passed; 568 in all, 0 `not ok`). Main had not moved, so the stack merged by fast-forward as gated.
- **Left open**: `card_ref` escapes a `cite-as` holding a backslash twice, and the `read-board.sh` title fallback raises with no `bash` on PATH; both filed in [Leftovers from the title-reading reviews: three one-line readers, a double escape, two loose bounds](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31d0f1fd-65a3-4751-abd1-54daa5309840).
