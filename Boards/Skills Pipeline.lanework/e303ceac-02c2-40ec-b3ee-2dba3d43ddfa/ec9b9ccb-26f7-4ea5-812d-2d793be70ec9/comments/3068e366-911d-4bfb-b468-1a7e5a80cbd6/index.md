---
schema: 1
kind: comment
created:  {at: 2026-12-05T20:52:32Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T20:52:32Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**FAIL-BEFORE: the shape table is red at the branch base on 30 of 46 rows (C) and 34 (en_US.UTF-8).**

- **Run**: `tests/smoke.sh --only by_read` on a copy of the base tree (`cd9f472a`) with the new section: stops at row 1, `awk: calling undefined function by_read` (no reader yet). Raw: [smoke-before-by_read.txt](attachments/3837c784-8780-42be-b062-84289b3d4c7a/blob.txt).
- **Per row**, both scripts as they stand at the base on the same throwaway board: arm-pass.sh and lint-leases.sh disagree with each other or with the YAML verdict on 30 rows under C. Raw: [rows-before.txt](attachments/7982323e-4175-406f-be95-8e6fca19ebda/blob.txt).
- **Expected values** checked once against libyaml: [yaml-check.txt](attachments/b73edd1c-9792-449c-b14b-075dc73d0f68/blob.txt). Departures on purpose: a bare value over two lines (row 14, first line only), a key written twice (rows 31-32: garbled, the parser keeps the last), a byte that is not UTF-8 (row 30: read as bytes, the parser refuses), `kind: Agent` (row 40: by_kind lowercases, as ruled).
