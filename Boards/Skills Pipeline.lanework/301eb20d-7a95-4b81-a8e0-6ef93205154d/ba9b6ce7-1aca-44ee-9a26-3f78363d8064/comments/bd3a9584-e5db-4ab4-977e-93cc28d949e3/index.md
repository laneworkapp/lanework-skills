---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: `label-card.sh` keeps stale and case-duplicate entries and relays out `waiting`.**

- **Evidence**: a throwaway board founded with the `type` kind, the card's two entries `bug` (rank 9, red) and `Bug`, plus a block `waiting`. `label-card.sh ... newone`: exit 0, both entries kept, rank 9 kept, no definition icon, `waiting` rewritten as one flow line. Flattening the two entries through the heal's `flattened` gives one `Bug` at rank 1 with the ladybug icon.
- **Decided**: `union_labels` writes like the app's `setLabelEntries`: re-stamp every readable entry, fold case duplicates (first kept), unreadable entries at the tail. `label-card.sh` drops `compact_fm`.
- **Rejected**: printing a line naming what was left alone, because the guide and the app both re-stamp on a labels write.
