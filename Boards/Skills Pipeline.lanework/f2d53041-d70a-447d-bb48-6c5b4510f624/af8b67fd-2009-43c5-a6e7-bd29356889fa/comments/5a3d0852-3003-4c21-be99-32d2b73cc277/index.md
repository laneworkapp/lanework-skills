---
schema: 1
kind: comment
in-reply-to: c94360d5-c282-444c-bcd0-297a7051f0e9
created:  {at: 2026-12-07T13:02:49Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T13:02:49Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**In plain terms:** the app has a repair tool that fixes damaged board files, and the skills keep their own copy of it. Our copy is five versions behind, and on some files it still deletes comments.

This card updates our copy. You earlier said to wait until this board holds the newer tool. The app only puts it there when a new enough build opens the board, and that has not happened yet. The newer tool does exist in the app's source code.

- **A, build now (recommended)**: copy from the app's source and test against the app's own examples. The comment loss gets fixed sooner.
- **B, wait**: build after the new app has opened this board, so the two copies can also be compared right here. Opening the board in the new build is enough to unblock it.

