---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:26:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:26:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: port heal v11's three hunks into `heal-board.py` as the proposal lists them, test-only commit first.**

- **Code**: `Doc` reads past the mark and `text()` drops it; `heal_file` notes H21 after taking `mark`; the stack hold, `drop_bom`, `BOM` and `BOM_SKIP` go; version 11; the `--apply` message.
- **Tests**: the three mark cases rewritten and the new side-by-side cases, all inside `sec_heal_board`, against this board's v11 healer read from the main checkout (the worktree still holds the v10 copy).
- **One departure**: the unparseable and non-UTF-8 case compares dry runs and tree checksums itself instead of using `heal_pair`, whose `sed` cannot read a non-UTF-8 file under a UTF-8 locale.
- **Docs**: `writes.md`, `docs/scripts/lanework.md`, the README sizes and the heal stamp in `CLAUDE.md`.
