---
schema: 1
kind: comment
created:  {at: 2026-12-07T12:58:43Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T12:58:43Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Check applied: the old compaction guard is already gone from `main` and is not brought back; the open call now cites the standing rulings and the owner's later comment.**

- **Decided**: no guard returns. The gate and the same-reading test in `compact_fm` stay as they are; v16's left-as-written read covers the heal only.
- **Decided**: the refused shapes of the script-write drop card stay as cases. Its compaction controls and pins move to keys the format names.
- **Rejected**: compacting unnamed keys in script writes to keep those cases as written. A script write would then lay out what the heal leaves.
- **Accepted limitation**: the smoke cases were read, not run against a v16 port, which does not exist yet.
- **Evidence**: on `main`, `77d7d67f` deletes the guard's code and `compact_fm` holds the gate and the same-reading test. v16's `heal_layout`, called on a throwaway card, rewrote `icon` and left `y1` and `pa` as written.
