---
schema: 1
kind: comment
created:  {at: 2026-12-02T17:11:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T17:11:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. The round 2 finding is fixed on branch `bom-readers` in two more commits (`514445d8`, `83bbcbc1`), not merged. As reported by the builder, not yet reviewed.

- **Rule**: when fitting a stack would change the weight of a lane that starts with a byte-order mark, `heal-board.py` leaves the whole stack as written, with a skip line naming the mark and the lane. A marked lane whose weight the fit keeps, or one outside the stack, does not hold the others back.
- **The reviewer's case** (weights 20, 20, 3, the middle lane marked): no repair, the skip line, every lane file byte-identical after `--apply`, and a second pass prints the same, in both locales. The new smoke case fails on the previous head.
- **Second case** (20, 20, 1 with the last lane marked): the two unmarked lanes are fitted and a second pass finds nothing to repair.
- **Evidence**: `smoke: 22 passed (sections: heal_board)`, `smoke: 1 passed (sections: heal_descriptors)`, `smoke: 14 passed (sections: static, versions, headers)`.
- **Not run**: the full smoke. The run started with round 2 was stopped, because the fix changed the tree under it.

Next: a review of this fix alone, with a fresh full smoke run alongside.
