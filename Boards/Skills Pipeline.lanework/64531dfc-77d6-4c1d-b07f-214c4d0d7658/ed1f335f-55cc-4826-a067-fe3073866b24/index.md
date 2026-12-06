---
schema: 1
kind: card
title: "The waiting and claimed keys are matched only in their plain spelling"
order: 4096
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-05T22:27:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:47:00Z}
---
The `waiting` and `claimed` tests, in the writers and their readers, still match only the plain spelling of the key.

## What is wrong

On a throwaway board, `post-ask.sh` on a card holding `waiting :` writes a second `waiting` key above the old one, which stays.

The readers and the drops move to the shared key rule together, or neither does.

## Source

Split from [the restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195).
