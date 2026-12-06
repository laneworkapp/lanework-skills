---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:56:17Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:56:17Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: moot on main, the guide floor refuses an older board before the body file is read; no build.**

- **Evidence**: [counsel's plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/81371959-bab1-41da-9e3f-766afa25a400/2c932802-d432-4e78-8cc5-02af890711dd). `post-ask.sh` calls `guide_floor` before it reads the body file. With a Latin-1 byte in `--body`, on main `4cbe68b5`: guide v104 exits 1 with the floor's line, in both locales; no guide files exits 1; guide v131 exits 1 with `not-utf8` from the lint, in both locales. No comment landed and `waiting` was unchanged in every run. The card's done-when is met as written; the guide floor landed as `e0139ecd`.
- **Not verified**: counsel read and ran those cases; nobody re-ran them after this.
- **Follow-ups**: on a current board the refusal does not name the caller's file. That is already in the approved card [utf8_free on post-ask.sh --body](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0).
