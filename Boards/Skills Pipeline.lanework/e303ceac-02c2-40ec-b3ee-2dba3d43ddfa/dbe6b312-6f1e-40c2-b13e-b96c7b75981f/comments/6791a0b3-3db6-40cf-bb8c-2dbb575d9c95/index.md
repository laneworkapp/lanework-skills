---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:32:08Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:32:08Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Evidence: `read-board.sh` reads 1200 cards in 0.46 to 1.54 s, was 72.9 s; tied lanes and cards in folder order; folded and tabbed titles whole. Branch `card/read-board` at a9f7e345.**

- **Change**: `skills/lanework/scripts/read-board.sh`, the body is now one `python3 -B` pass over `heal-board.py`'s `Doc`; `priorities_of` runs once, its output read as a `<(...)` file and joined by card folder name. `tests/smoke.sh`: seven cases in the pick-order part of `sec_arm_pass`. `lib.sh` untouched.
- **FAIL-BEFORE** (merge-base 550aedc4, unchanged script): `--only arm_pass` stopped at the first new case, `tied cards: read-board.sh 'bbbbbbbb aaaaaaaa ', arm-pass.sh 'aaaaaaaa bbbbbbbb '`, 17 ok before it. The same cases run one by one against the unchanged script: lane ties FAIL (`Alder` before `Yonder`), folded FAIL (`long text, folded over  [dddddddd]`), tab FAIL (`tab  [inside^Ic]`), timing FAIL (72.943 s; 1200 card lines, 172 priority lines), marked and broken card PASS (a regression guard).
- **PASS-AFTER**: `smoke.sh --only founding,arm_pass,cite_as,usage_guard,signature`: `smoke: 78 passed`, both before and after the CRLF fix below; timing case 1.540 s, then 0.457 s. `--only static,headers`: `smoke: 9 passed`. `check-refs.sh`: 282 references, 0 missing. `check-sizes.sh`: 61 rows, 0 wrong.
- **Scratch, 1229-card board** (1129 in Done, one in seven with a priority, one in eleven with `cite-as`, one in 97 with no `order`, plain, escaped and single-quoted titles): old 127.5 s, new 1.43 s. Sorted line sets identical once the old `\"` and `'...'` are decoded; equal-order groups in the same sequence (391), 232 of them reordered inside, each now in folder-name order.
- **Old vs new on the 54 boards the scoped run left**: 48 byte-identical. The rest: ties reordered (Ties, Pad9, CiteZ); `cite-as` from the parsed value (`"q9" # c` prints `q9`, `Q15 # x` prints `Q15`); a CRLF card: old printed `999999999 e3000000-…-000000000013  []` (empty title, the tab split shifted the id), new prints `15360    Ideas: CRLF card with waiting  [e3000000]` in its place.
- **Decided**: `order` and the board `id` print from the parsed file's own line, falling back to the `fm_value` read only when `Doc` can't read the file. A first cut printed `fm_value`'s read and sorted by the parsed value, so the CRLF card sorted at 15360 but printed 999999999; caught by the board comparison and fixed before commit.
- **Raw logs**: in the build scratch dir: `fail-before-arm_pass.log`, `fail-before-replica.log`, `after-replica.log`, `pass-after-scoped.log`, `pass-after-scoped2.log`, `static-headers.log`, `board-compare.log`, `synth-*.txt`.
