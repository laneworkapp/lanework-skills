---
schema: 1
kind: card
title: "start-card.sh overrides a move made mid-start, and calls a vanished card not started"
order: 1024
labels:
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-08T02:25:04Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T02:25:04Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Two faults in `start-card.sh`, older than the shared-reader work, found in review of [One frontmatter reader](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced)'s `work` batch. Both reproduced with injected moves, not a real two-process race.

1. **A move made during the start is overridden.** The card moved Approved → Done between the lane check and the stake: the script prints a raw "No such file or directory" from `lease.sh`, exits 0, takes the card Done → Active and posts the START. The Approved gate was decided on the old lane. Possible fix: `move-card.sh` takes the lane the card is expected in and refuses otherwise.

2. **A card gone is reported as not started.** Interrupted after the START landed, with the card then in the trash: the message says "no START by this call", but the START is on the trashed card. Possible fix: say the card is gone and the outcome unknown.
