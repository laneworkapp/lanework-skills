---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:54:15Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:54:15Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a side that deleted a lane or board file never removes the other side's change to it, and no copy is reported without being written.**

- **Approach**:
  - Deleted on our side, changed on theirs → their file is written and staged. It mirrors the branch that already keeps ours against their delete, and the card rule in `rules.md` (the surviving side's whole card). The report names the path and the side that deleted it, in its own line, not under "Kept ours for".
  - Deleted on both sides → removed, as today.
  - A lane or board added on both sides under one id → ours, with the other side's title and body inline under the merged-from heading, as the lane and board body rule does. Done in `merge_doc`, so the driver gets it too and no loss is returned.
  - Frontmatter that does not read, changed on both sides → ours, theirs whole beside it as `index.theirs.md`, returned as an extra, as the rule for any other board file.
  - The loop then receives no loss text for a lane or board; a test holds that.
- **Not**: a merge comment (a lane or board has no thread); the text in the report (a report is not a place for a body); the delete winning (it loses a change with one report line, and the mirror case already restores).
- **Split and order**: one worker. After the batch of [the lane spelling card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd) and [the restamp bytes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89); never beside [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), either order. `rules.md` gains the delete rule for a lane or board file, `docs/scripts/merge.md` the same, `README.md` § Sizes the new count.
- **Tier**: sonnet.
- **Review**: adversarial: the change decides which side's file survives a merge.
- **Verify**: through the pass on a throwaway repository, red first: a lane `index.md` deleted here and changed there → their file on disk and staged, named in the report; a lane added on both sides with different bodies → both bodies in the file, no line saying a copy "is below"; unreadable frontmatter changed on both sides → `index.theirs.md` holds their bytes. The same three for a trashed lane and a board `index.md`. Green before and after: ours changed against their delete keeps ours; deleted on both is removed; the board validator passes after each.
- **Open calls**: none.
- **Back if**: the validator or the app's reader fails a lane or board folder holding `index.theirs.md`; restoring a deleted lane's `index.md` undoes a placement the lane-gone rows made in the same run; 5f8521cb lands a change to the same loop first.

