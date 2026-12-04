---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:02:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:02:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: migrate checks the key it would write and skips what it cannot convert cleanly**

- **Scope**: `migrate-asks.py` runs its options through `ask_problems`, skips a doubtful long non-ASCII label, and matches the old first-letter test; `rules.md` follows; five fixtures
- **Verify**: the five fixtures in the `migrate` smoke loop, red before the change and green after, plus `ask-key.py check` on every converted comment; the full smoke before merge
- **Where**: branch `card/migrate-check`, fixer then an independent reviewer, evidence on this thread
