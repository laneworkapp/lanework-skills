---
schema: 1
kind: card
title: "read-board breaks order ties by title, not by folder name"
order: 7168
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:47Z
---
## What is wrong

`read-board.sh` pipes `order<TAB>title<TAB>id` into `sort -n`, so cards with equal `order` sort by title. `references/reading.md:5` says ties go by folder name, and `arm-pass.sh:113-115` does that. The two can disagree on the top card of a lane.

## Repro

On a copy of a large board, a Done lane with many equal orders: 413 of 1131 positions differed from a sort by (order, folder name).

## Files

- `skills/lanework/scripts/read-board.sh:27-30`
- `skills/lanework/references/reading.md:5`
- `skills/watch/scripts/arm-pass.sh:113-115`

## Done when

`read-board.sh` and `arm-pass.sh` give the same order for a lane with tied orders, and that order is the one `reading.md` states. Smoke has a lane with two tied cards. Not established: what the app itself uses to break a tie; shaping should read it from the app and follow it.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
