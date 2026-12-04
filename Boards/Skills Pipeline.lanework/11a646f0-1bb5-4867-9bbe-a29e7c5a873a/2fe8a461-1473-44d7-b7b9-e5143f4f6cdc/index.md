---
schema: 1
kind: card
title: "heal-descriptors reads a null title as text where heal-board reads null"
order: 4096
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T17:17:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T17:17:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`heal-board.py` reads a title spelled `~`, `null`, `Null` or `NULL` as null. `heal-descriptors.py` reads the same spellings as text in `Document.title`, so the two disagree on which lanes have a title.

## Proposal

`Document.title` in `skills/lanework/scripts/heal-descriptors.py` treats those four spellings as null, as `heal-board.py` does. A smoke case in `sec_lane_actors` covers each spelling.

## Source

A note from the review of [Heal passes and the read disagree on a plain title with a space before a number sign](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403c7645-0532-45d0-bc6b-cfcd378104b8).
