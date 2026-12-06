---
schema: 1
kind: card
title: "A merge drops a lane or board title when the body already holds a merged-from heading"
order: 32768
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:43:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:49:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:19:46Z
---
A merge drops a changed lane or board title with no loss line when the body already holds a `## Merged from the earlier edit` heading.

## What is wrong

Run by counsel on `merge_doc`: title changed on both sides, bodies equal, heading present. No loss is listed and the earlier title is gone.

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622/a4c9ef60-8bf8-4b18-bd60-4f980181d021) on [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622). It queues after that card on the same script.
