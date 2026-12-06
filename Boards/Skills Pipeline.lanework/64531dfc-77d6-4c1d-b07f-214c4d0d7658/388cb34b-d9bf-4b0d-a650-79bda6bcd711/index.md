---
schema: 1
kind: card
title: "The two Python restamps add a second modified key beside a spaced or quoted one"
order: 5120
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}, {text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T22:27:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:47:00Z}
---
The two Python restamps, in `heal-descriptors.py` and `lanework-merge.py`, can write a second `modified` key beside a spaced or quoted one.

## What is wrong

- `heal-descriptors.py` `render` matches only a line starting `modified:`, and wrote a second key beside `modified :`.
- `lanework-merge.py` handles `modified :` and writes a second key beside `"modified":`.

## Source

Split from [the restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195).
