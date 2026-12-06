---
schema: 1
kind: comment
in-reply-to: e5f5995d-b431-45ae-876f-b5b5602cd0cc
created:  {at: 2026-12-06T01:50:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:50:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Ruled, the back-if**: the lane path's loss is fixed in this card. Read and confirmed: `merge_bytes` takes `.trash/<uuid>/index.md` as a card document, and the `others` loop keeps a loss's line and drops its text. Built without the fix, this card would move a trashed lane in another spelling from the path that keeps its earlier body to the one that drops it. A card landed first would need this card's test anyway.
  - `merge_bytes` gives the document kind `lane` to `.trash/<uuid>/index.md` when any side reads as a lane, by the one test `cmd_resolve` uses. One function, two callers. The earlier title and body then stay inline, as for a live lane, in the driver too.
- **Ruled, a new card**, landing after this one, not built here: the `others` loop. Two faults, both read. A path with no "ours" side is removed, so a lane deleted on our side and changed on theirs loses their change; the reverse keeps ours. And a loss text is dropped where `merge_doc` still returns one for a lane or board: no base, or frontmatter that does not read.
- **Ruled, CRLF before `split_doc`, and `README.md` § Sizes**: stand.
- **Change**, What is wrong: the delete case moves out, to a Risks line naming the new card.
- **Change**, Proposal and Files: the `merge_bytes` line above; Files names `merge_bytes` beside `cmd_resolve`, and the `rules.md` line says a trashed lane merges as a lane.
- **Change**, Verification:
  - Red first: a trashed lane, plain spelling, title and body changed on both sides, on `merge_bytes` and through the pass. The earlier title and body are under the merged-from heading, with no loss text.
  - The three other spellings no longer wait: the same files as the plain spelling.
  - Green before and after: a trashed card changed on both sides still gets its merge comment.
- **Change**, Done when: "No trashed lane loses text it keeps today" holds for a merge with a base and frontmatter that reads. The rest is the new card's.
- **Change**, Risks, Open calls, Recommendation: the first risk becomes the residue above; nothing waits on counsel.
