---
schema: 1
kind: card
title: "New boards' Approved lane text omits the open-call limit"
order: 240640
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-08T10:21:55Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T12:08:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This repeats [the Approved lane body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/15c01af1-21e1-4e69-a8a7-573b8e2df70f), which is already shaped and in Approved, so nothing is left to do here.

## What is wrong

The Approved row of `skills/lanework/templates/pipeline-lanes.md` reads:

> The build queue: highest priority first, then in lane order. Approval is the go-ahead: an agent takes the first card into Active unasked. The spec is frozen: a scope change bounces the card to Shaping.

It says nothing about an open call you have not ruled.

## Boards already founded

Checked with the heal on throwaway boards.

- The two older "go-ahead" strings in `heal-descriptors.py` are earlier template bodies, not this one. They stay.
- A template change alone reaches no founded board: the heal reports 0 changes.
- With today's body also added to the heal's list of older bodies, a board carrying it word for word gets the new text.
- A body you edited is left as it is.

The other card's proposal already covers all of this.

## Proposal

None here. Build [the Approved lane body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/15c01af1-21e1-4e69-a8a7-573b8e2df70f). Its one condition, that [the Approved row card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53) be in Done, is now met.

## Open calls

None.

## Recommendation

Fold into [the Approved lane body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/15c01af1-21e1-4e69-a8a7-573b8e2df70f): same file, same fix, and nothing to add to it.

## Source

Found while shaping [the Approved row card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53).
