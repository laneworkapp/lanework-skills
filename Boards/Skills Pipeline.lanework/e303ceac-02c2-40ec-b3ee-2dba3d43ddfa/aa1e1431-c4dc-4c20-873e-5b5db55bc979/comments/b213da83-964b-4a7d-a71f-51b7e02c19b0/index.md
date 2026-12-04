---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:36:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:36:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a folded or tabbed title reads as one line with every whitespace run one space, the same in every locale and in linear time, merged to main as `3520cd2c`, `4ab90a97`, `96ebda32` and `1273b9bc` (reviewed as `14dd0205`, `71045fb4`, `94e9d1e1` and `a5f5604f`, the same changes before clean rebases).**

- **What changed**: `fm_title` in `skills/lanework/scripts/lib.sh`, used by `skills/watch/scripts/arm-pass.sh`, `skills/lanework/scripts/lease.sh` `list` and `card_ref`; cases in `tests/smoke.sh`.
- **Fail-before**: on the earlier scripts `arm_pass` stopped after 23 ok and `lease` after 29 ok. In the second round, before its fix, `arm_pass` stopped after 26 ok on `fm_title` under `LC_ALL=C`, and a 9000-character title took 6.08 s under C and passed 10 s under UTF-8. After: `arm_pass` 49, `lease` 65, `static` 6, `founding` 16 and `cite_as` 10 passed; 9000 characters in 0.02 to 0.05 s ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/d5d036b6-c969-4f6b-9a10-1e34ad0aeb83), APPROVE; [delta verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/6591f940-32ac-4f29-92e3-5fcef1730a78) on the second round, APPROVE).
- **Gate**: full smoke on `1273b9bc`, the head of the four stacked cards, six groups in parallel: all six exit 0 (78, 133, 105, 166, 68 and 18 passed; 568 in all, 0 `not ok`). Main had not moved, so the stack merged by fast-forward as gated.
- **Left open**: `frontier.sh`, `start-card.sh` and `read-board.sh` still read a title as one line, and two bounds are loose; filed in [Leftovers from the title-reading reviews: three one-line readers, a double escape, two loose bounds](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31d0f1fd-65a3-4751-abd1-54daa5309840).
