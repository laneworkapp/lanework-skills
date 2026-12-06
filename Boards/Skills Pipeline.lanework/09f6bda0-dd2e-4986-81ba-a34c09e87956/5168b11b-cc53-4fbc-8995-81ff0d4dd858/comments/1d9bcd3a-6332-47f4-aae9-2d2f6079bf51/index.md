---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:08:21Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:08:21Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: change `bsnap`, add the guard and one case inside `sec_braces`, then three `static,braces` runs one after another.**

- **Order**: red with a constant `bsnap`, red with the guard calls removed, then green on the committed text. Both red variants are temporary edits, never committed.
- **Guard**: one small helper in `sec_braces`, called by `svcheck` and `svrefused`, so removing its two calls is the whole second red variant.
- **One commit**: the card and the prompt ask for one, so there is no separate test-only commit.
