---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:55:52Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:55:52Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: red cases first in one commit, then one fix in `lib.sh`, on `fix-wrong-key` (cut from land-3 at 2daf11cb).**

- **Code**: `lib.sh` only. One Python source (`uncomment` plus the shared read and the cut-short check) held in a shell variable, run by `compact_fm`, `union_labels` and `union_lane_defaults`. The merge scripts and `heal-board.py` stay as they are.
- **Guard**: `compact_fm` sets a key's span name aside when a comment is in it, bar the key-line comment `key_comment` carries; a quote left open counts as one.
- **Cases**: `sec_lease`, `sec_filing_defaults` and `sec_board_writes`, one contiguous block each, seen red on the unchanged source.
- **Order**: red commit, FAIL-BEFORE run, fix commit, PASS-AFTER run.
