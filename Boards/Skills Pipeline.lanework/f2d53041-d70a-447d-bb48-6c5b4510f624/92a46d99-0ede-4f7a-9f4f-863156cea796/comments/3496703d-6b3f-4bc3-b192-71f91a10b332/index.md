---
schema: 1
kind: comment
created:  {at: 2026-12-07T13:26:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T13:26:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The app's validator moved to v15 on its `main` (`bd8e7f40a`); this build should copy from there, not from v13 or v14.**

It adds one ask vector, `reject/labels-unicode-14-case.md`, with its `expected.json` entry, and a fixed table so answer labels compare the same under Python 3.9 (the app's `Schema/1/ASK.md`). Recount the failures at build time. Reported by the app's session; commit and file confirmed here.
