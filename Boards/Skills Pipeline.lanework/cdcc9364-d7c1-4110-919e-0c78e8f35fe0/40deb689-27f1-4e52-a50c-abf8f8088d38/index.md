---
schema: 1
kind: card
title: "post-ask writes the reserved handle as typed, so --for Anyone lands as Anyone"
order: 7168
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T22:35:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T22:35:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`post-ask.sh --for Anyone` writes `Anyone` into the ask: the reserved handle is recognised ignoring case but written as typed.

## Proposal

- `skills/work/scripts/post-ask.sh`: write the reserved handle in lower case whatever case was typed, or refuse any other spelling; pick one and say so in the header.
- A case in `tests/smoke.sh` `sec_post_comment`.

Older than the repeated-handle fix and outside what it changed.

## Source

A note from the review of [post-ask refusal misplaces the fault and a repeated --for handle is not removed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7).
