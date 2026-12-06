---
schema: 1
kind: card
title: "The Approved lane body and the heal descriptors still word an approved card as the go-ahead"
order: 3072
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T14:58:41Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:58:41Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The wording that makes an Approved card "the go-ahead" also sits in `skills/lanework/templates/pipeline-lanes.md` (the Approved lane body written onto every new board) and in two strings of `skills/heal/scripts/heal-descriptors.py`. An agent reads the lane body on the build path, so it may feed the fault that card 6cb61133 fixes in `board-kinds.md`.

The heal matches old lane text, so changing the wording means carrying the old text as a known older form; that is why 6cb61133 leaves these out.

Found by the shaper of card 6cb61133. Decide whether to change them after 6cb61133 lands and its scenario figures show whether the lane body matters.
