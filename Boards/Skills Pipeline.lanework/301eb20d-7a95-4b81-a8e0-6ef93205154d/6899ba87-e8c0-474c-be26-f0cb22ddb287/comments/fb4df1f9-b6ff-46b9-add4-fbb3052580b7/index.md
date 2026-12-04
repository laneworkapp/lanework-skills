---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Confirmed: the watcher missed every second same-size write made in the same second, and `%Fm` in the snapshot fixes it.**

- **Decided**: snapshot format `%Fm %z %N`, header worded to say a bare `touch` counts as a write.
- **Rejected**: a content hash, because it cost 0.33 s per burst against 0.055 s on a 1229-card board, and the `touch` noise it would drop is already harmless under `events.md` item 6.
- **Evidence**: short-lived `watch-boards.sh` on a throwaway board, `order` 1111 then 2222 0.62 s apart in one second, three runs: 6 `CHANGED` lines for 9 writes. A copy with `%Fm`: 9 for 9.
