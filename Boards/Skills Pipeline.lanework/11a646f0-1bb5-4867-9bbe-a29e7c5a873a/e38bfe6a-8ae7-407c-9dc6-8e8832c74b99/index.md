---
schema: 1
kind: card
title: "Four readers match a comment's created key only in its plain spelling"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T14:55:43Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:55:43Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Four programs read a comment's `created` key with the plain-spelling pattern, as `lint-stamps.sh` did: `newest` in `post-ask.sh`, `lint-waiting-clears.sh`, `arm-pass.sh` and `lib.sh` (the comment-time reader near line 882). A comment written with a quoted or spaced `created` key (`"created":`, `created :`) is read as having no time, so the newest-comment and waiting-clears checks can pick the wrong comment.

Found by counsel on card e9de9c63, which fixes `lint-stamps.sh` only. Read, not run.

**Fix**: read each with `FM_KEY_FN` as e9de9c63 does, with a red case per program; check whether the heal and the app write such a spelling at all before sizing this.
