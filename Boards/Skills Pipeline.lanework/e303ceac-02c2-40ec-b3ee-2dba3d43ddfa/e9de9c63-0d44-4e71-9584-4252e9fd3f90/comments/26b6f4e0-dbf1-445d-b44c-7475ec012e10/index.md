---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**A respelled top-level key is now refused by name instead of passing the stamp lint unread, main at dd14bb2e.**

- `skills/work/scripts/lint-stamps.sh` on `modified :`, `waiting :`, `"modified":`, `"created":`, `'modified':`: exit 2, `quoted-key` or `blank-before-colon`, `unread`.
- The block and CRLF forms of those rows are refused the same way.
- `my_key:` with a block, and an empty `waiting:`: silent, exit 0.
- The refusal of these spellings is the parent card's design.
