---
schema: 1
kind: comment
created:  {at: 2026-12-07T04:53:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:53:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The app's healer has moved past the port.** Heal script v13 and validator v11 landed in the app repo (`727dc616d`), reported by the app's watch session; the commit is there, its contents not yet read here. Our port `heal-board.py` is at v11.

- v13 writes control characters as `\xNN`; the port still writes them raw or as `\uNNNN`. This also bears on [the control-character card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc): port the app's spelling, not the `\uNNNN` its body proposes.
- Also announced, not yet landed: guide v137, heal v14, validator v12, with the board scripts moving from `.schema/bin/` to `.bin/`.
