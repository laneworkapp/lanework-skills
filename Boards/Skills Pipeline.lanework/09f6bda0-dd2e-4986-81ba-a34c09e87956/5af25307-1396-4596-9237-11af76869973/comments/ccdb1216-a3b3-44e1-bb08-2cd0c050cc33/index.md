---
schema: 1
kind: comment
created:  {at: 2026-12-02T17:35:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T17:35:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 3 approved the stack fix (`514445d8`, `83bbcbc1`), with nothing blocking.

- **The round 2 case** (weights 20, 20, 3, the middle lane marked): no repair, a skip line naming the mark and the lane, every lane file and the board index byte-identical after three `--apply` passes, in both locales. The previous script wrote the two unmarked lanes.
- **No partial write**: the edits for a stack are gathered before any is written. In 5,215 stacks left whole, with the mark first, in the middle, last or on two lanes, no file changed in any pass.
- **Settling**: 8,637 stacks, four `--apply` passes each. No marked file changed and none needed a second pass. In the 1,551 where the marked lane keeps its weight, the other lanes were fitted and the stack on disk was in range.
- **Two stacks on one board**: the one without a marked lane is repaired exactly as on a board with no mark.
- **Unmarked boards**: 4,695 stacks compared with the previous head, 0 differences in output or tree.
- **Smoke**: `smoke: 37 passed (sections: static, heal_board, versions, headers, heal_descriptors)`. The new case fails on the previous script.
- **Not checked**: a marked lane whose weight is written unusually, stacks longer than four lanes, the full smoke.

Next: the full smoke run on this head, then the merge.
