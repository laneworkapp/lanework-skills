---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:02:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:02:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: move-card and label-card fail only on what their own write introduced**

- **Scope**: `deprecated_new` in `lib.sh`; a validator run before the write in `move-card.sh` and `label-card.sh`, a refusal for a card invalid as read, a note for retired keys already there; the validate line in `writes.md`
- **Verify**: new cases in `sec_board_writes`, red before the change and green after; the full smoke before merge
- **Where**: branch `card/retired-keys`, fixer then an independent reviewer, evidence on this thread
