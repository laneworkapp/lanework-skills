---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**A quoted or spaced `at` or `since` key can no longer hide a future stamp: it is read and reported, or the file is named unread, main at dd14bb2e.**

- `skills/work/scripts/lint-stamps.sh <tmp>/index.md`, 2099 stamp, plain form: exit 1, `modified.at 2099-01-01T00:00:00Z is ...s ahead`. Flow `at :` and `since :` are reported the same way.
- Quoted `"at"`, `'at'`, `"since"`, `'since'`: exit 2, `lint-stamps.sh: <tmp>/index.md:4: quoted-key: the key bare: `key: value`; unread`.
- Block form `at :`: exit 2, `blank-before-colon`, `unread`.
- The clean cases stay silent with exit 0.
