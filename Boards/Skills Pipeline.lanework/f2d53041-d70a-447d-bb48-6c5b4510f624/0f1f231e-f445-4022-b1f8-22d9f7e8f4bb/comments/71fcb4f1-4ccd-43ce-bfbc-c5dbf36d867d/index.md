---
schema: 1
kind: comment
created:  {at: 2026-12-07T11:51:37Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:51:37Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: build the path fix and the v137 read here, and move the healer port to its own card (one open call).**

- **Decided**: `.bin/` first, then `.schema/bin/`, first present decides, as the app's healer does. The tests and the merge driver are in scope: the filed card named neither.
- **Rejected**: porting heal v14, as filed. The app is at v16, so a v14 port would be stale on arrival.
- **Evidence**: throwaway board in the new layout with the app's v16 healer and v13 validator. `file-card.sh` skipped validation (exit 0). `heal-board.py --apply` removed 2 of 2 comments inside `labels` with no record; the board's healer recorded both. Merge and test findings are by reading, not run.
- **Accepted limitation**: skill text was not read against v137 section by section; that is the build's work.
