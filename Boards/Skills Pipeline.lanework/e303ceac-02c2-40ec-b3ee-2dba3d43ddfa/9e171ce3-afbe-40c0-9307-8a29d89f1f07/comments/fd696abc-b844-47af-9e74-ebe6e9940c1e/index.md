---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:05:09Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:05:09Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Verified: a lone `\r` is written as `\n` inside quotes under 3.9.6, and the new case passes under both Pythons.**

**Decided**: `to_csv` in both converters maps `\r\n` and `\r` to `\n` per cell. The Obsidian copy stays identical. `mapping.md` carries the line-endings clause, and the README word counts follow (`check-sizes` 0 wrong).
**Evidence**: FAIL-BEFORE at 550aedc4 under `/usr/bin/python3`: `board.csv holds a carriage return byte: ...first\rsecond,` unquoted. PASS-AFTER at 7392af5e: `tests/smoke.sh --only import` 1 passed; `import-case.py` 21 ok lines under each of `/usr/bin/python3` and `python3`; `check-refs` 282 references, 0 missing. The case asserts no `\r` byte, 5 rows, card body `first\nsecond` and comment `a\nb` read back with `csv.reader`, and `must_be_valid`. Raw output is in the fixer's scratch folder `build/import/`.
