---
schema: 1
kind: comment
created:  {at: 2026-12-04T15:02:53Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T15:02:53Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan: smoke cases first, red on 19280f5d, then `union_labels` and `label-card.sh`, then `writes.md`.**

- **Cases**, one block in `sec_board_writes`, replacing the compact_fm case (it asserts the relayout this card removes): the repro on a fresh pipeline board with the `type` kind and the borrowed validator; a kindless entry kept as written at the tail; a label already on the card byte-identical; a block `icon` left as written; the position-shift case from review note 3 on 487cca07 (a kindless entry at index 0 moves to the tail, its DEPRECATED line's pointer changes, `label-card.sh` still exits 0 with the note).
- **union_labels**: readable entries (`entry_of` as written) flattened, then the new ones, folded by kind and text case-insensitively with the first kept, then unreadable entries as written. The early no-op exit stays first, so a read never re-stamps.
- **label-card.sh**: no `compact_fm`; header says the list is re-stamped.
- **Verify**: `--only board_writes`, plus `braces`, `label_kinds`, `filing_defaults`, `plan`, `arm_pass`, `lease`, `signature` (sections calling `label-card.sh`, `--label` or lane defaults).
