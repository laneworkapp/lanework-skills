---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:31:55Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:31:55Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Built: `union_labels` re-stamps, folds and keeps unreadable entries at the tail; `label-card.sh` drops `compact_fm`. `card/union-labels` at `467abd81`, rebased on main `25b00107`.**

- **FAIL-BEFORE** (measured, `--only board_writes` at `19280f5d` with the new cases): 10 ok, then a stop on the repro. Labels came out as `bug` rank 9, `Bug`, `newone`, and `waiting` relaid out as one flow line, which is the card's observable. Position shift, run by hand at `19280f5d`: exit 0, `{text: "Old"}` stayed at index 0, `work` not re-stamped, DEPRECATED pointer `labels/0`. Raw: `fail-before.txt`, `fail-before-shift.txt` in the build dir.
- **After**, measured: `board_writes` 31 passed (was 28: 4 new cases, and 1 compact_fm case replaced by the block-icon case), and 31 again after the rebase. Other sections: `braces` 19, `label_kinds` 25, `filing_defaults` 8, `compact_form` 1, `plan` 19, `discovery` 46, `arm_pass` 43, `lease` 64, `signature` 13. `check-refs` found 0 missing; `check-sizes` 0 wrong (the README rows for `writes.md` are now 2,687 and `lanework` 6,192).
- **Cases**:
  - The repro: one `Bug` at rank 1 with the ladybug icon and the `Type` kind, its `color: red` kept, then `newone`; `waiting` byte for byte; the board validates.
  - A label already on the card: byte-identical, including on a card that still has stale entries.
  - Position shift (review note 3 on 487cca07): a kindless entry at index 0 ends as written at the tail. Its DEPRECATED pointer moves from `labels/0` to `labels/2`, and the result is still exit 0 with the note.
  - A block `icon` is left as written.
- **Decided**: "readable" means `entry_of` on the entry as written, so an entry with no `kind` or a bare string goes to the tail (the guide: such entries are not read). The no-op check still matches on the normalized entry, as before.
