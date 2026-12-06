---
schema: 1
kind: card
title: "hide_commented raises on a bad unicode escape and the write is refused"
order: 9216
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T11:50:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T11:50:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`hide_commented` in `lib.sh` raises `ValueError` on `- "\uZZZZ"` directly under a key. `compact_fm` then exits 1 and the write (a lease stake, a label write) is refused, where a value it cannot read should be left as written. It predates card 2d46e2e9 (found by that card's adversarial reviewer, verdict 920165e4); the new `hide_unread` guard already treats a guard error as a reason to hide the key.

**Fix**: make `hide_commented` follow the same rule (an error hides the key, the write lands), with a red case for a bad `\u` escape under a key.
