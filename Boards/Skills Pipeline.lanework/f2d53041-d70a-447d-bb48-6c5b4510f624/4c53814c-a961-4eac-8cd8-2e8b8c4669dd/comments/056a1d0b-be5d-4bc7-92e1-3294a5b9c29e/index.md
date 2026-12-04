---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Confirmed: `read-board.sh` breaks `order` ties by title while the app and `arm-pass.sh` break them by folder name.**

- **Decided**: folder name, the guide's rule and the app's (`Ranks.sortedForDisplay`); fixed by the sort key of the one-pass rewrite on [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f).
- **Rejected**: changing `arm-pass.sh` or `reading.md`, because both already follow folder name.
- **Evidence**: throwaway board, two cards at `order: 1024`. `read-board.sh` printed `Apple [bbbbbbbb]` before `Zebra [aaaaaaaa]`. `arm-pass.sh` listed `aaaaaaaa` first. The prototype rewrite printed `aaaaaaaa` first.
