---
schema: 1
kind: comment
created:  {at: 2026-12-05T00:55:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T00:55:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a card or lane whose `title`, `cite-as` or `order` is written twice is read from the last occurrence by every script, as the app reads it, merged to main as `9ed0c64e`, `d67da775` and `53f5a151` (reviewed as `bc115cb2`, `4541fe08` and `14c86020`, the same changes before clean rebases).**

- **What changed**: `skills/lanework/scripts/read-board.sh` reads the last occurrence, also when the last `title` or `cite-as` is not a string; `fm_last` is new in `skills/lanework/scripts/lib.sh` and `fm_title` takes the last `title:`; the three `order` reads in `skills/watch/scripts/arm-pass.sh` use `fm_last`; cases in `tests/smoke.sh` `sec_arm_pass`.
- **Fail-before**: on the earlier scripts the new case stopped at "read-board.sh on duplicated title, order and cite-as: want last of each", and in round 2 at "non-string last title and cite-as"; the lane-order and Approved-pick mutants are red. After: `arm_pass` 55 passed, and 168 across `arm_pass,founding,lease,cite_as,watch,static,versions` ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4ff97f06-8be4-4283-8009-db6fe939e588/d3ddc1ee-bcb1-4439-8e2c-b684bd526e35), APPROVE after one round of changes).
- **Gate**: full smoke on `b07e825e`, the head of both cards stacked, six groups in parallel: all six exit 0 (79, 134, 106, 172, 68 and 18 passed; 577 in all, 0 `not ok`). Main then moved by board commits and by prose-only commits to Markdown files this change does not touch; the branch was rebased with its five files byte for byte as gated, and on the rebased head `static,versions` passed 11, `check-refs.sh` read 301 references, 0 missing, and `check-sizes.sh` 64 rows, 0 wrong. No second full smoke: the lead ruled the prose-only drift covered by those checks.
- **Left open**: a carriage return hides a key from the shell readers, `cite_of` still takes the first `cite-as`, and `title :` splits the readers; filed in [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2).
