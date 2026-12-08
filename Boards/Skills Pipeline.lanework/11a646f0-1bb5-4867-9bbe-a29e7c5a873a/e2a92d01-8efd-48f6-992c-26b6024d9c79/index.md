---
schema: 1
kind: card
title: "New boards' Approved lane text omits the open-call limit"
order: 2048
labels:
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-08T10:21:55Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T10:21:55Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
New boards' Approved lane text says the owner's move is the go-ahead, with no word about unanswered open calls.

- **Where**: `skills/lanework/templates/pipeline-lanes.md`, the Approved lane body, which an agent reads before building.
- **Also**: two strings in `skills/heal/scripts/heal-descriptors.py` match that old lane text, so a wording change has to keep the heal working.
- **Why**: the skill's rule is that approval rules no open call. This text reads the other way.
- **Source**: found while building [the Approved row card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53).
