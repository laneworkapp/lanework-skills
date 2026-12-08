---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**A respelled `created` key on a comment now gets the file refused or named unread, never silently skipped, main at dd14bb2e.**

- `"created":` and `created :`: `<path>:4: quoted-key` (or `blank-before-colon`) `...; unread`; `lint-waiting-clears.sh` and `lint-leases.sh` exit 2, `arm-pass.sh` prints `unread` rows.
- `settle-question.sh`, `post-ask.sh`, `post-comment.sh`: exit 1, `; nothing written`, tree unchanged.
- A takeover `lease.sh stake` still succeeds (exit 0), names such a comment `unread` and prints no `prior:` line for it.
- `"in-reply-to":` is refused too, so it is not taken as a click.
