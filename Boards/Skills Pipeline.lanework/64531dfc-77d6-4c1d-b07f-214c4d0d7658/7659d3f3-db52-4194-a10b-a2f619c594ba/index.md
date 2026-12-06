---
schema: 1
kind: card
title: "label-card drops a short-indented label without a word on a board with no validator"
order: 2048
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T22:25:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:47:00Z}
---
On a board with no validator, `label-card.sh` silently drops a label whose entry is indented short, and exits 0.

## What is wrong

A block `labels` list with one entry indented less than the others is rewritten without that entry. Exit 0, no message. A board that carries its validator was not measured to do this.

Reported while shaping; not independently reproduced.

## Source

Found by the shaper of [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70).
