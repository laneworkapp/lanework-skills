---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Confirmed: edits to the guide, a lane body, the board sheet and `.schema/HEAL.md` each print a `CHANGED` line that no `events.md` rule covers.**

- **Decided**: a new `events.md` item 9 (re-read the file, re-run `arm-pass.sh` on a scope change, stop and release a held card in a lane now out of scope, `.schema/` is no event), and a pointer from `arming.md`.
- **Rejected**: dropping these paths from the snapshot, because lane edits are owner instructions the watch must see.
- **Evidence**: short-lived `watch-boards.sh` on a throwaway board printed four `CHANGED` lines, one per edit. The app's `AgentGuide.swift` rewrites the guide only when missing or older, so a guide event means an app update.
