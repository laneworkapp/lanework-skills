---
schema: 1
kind: card
title: "A smoke check calls has_bom, which does not exist, so it can never fail"
order: 2048
created:  {at: 2026-12-07T06:06:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T06:06:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`tests/smoke.sh` calls `has_bom`, which is defined nowhere in the file, so the check that `heal-board.py --apply` removed a byte-order mark can never fail.

The run prints `command not found` and goes on. Seen on `main` at `f1e369e9` (line 6540 after part 3's first batch).

**Wanted**: the helper defined (or the check rewritten), seen failing on a card that keeps its mark. Worth a look at why a missing command does not stop the section.
