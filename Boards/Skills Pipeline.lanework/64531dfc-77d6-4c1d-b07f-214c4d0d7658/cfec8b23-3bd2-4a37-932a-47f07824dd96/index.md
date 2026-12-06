---
schema: 1
kind: card
title: "A file added on both sides keeps only the other side's body: its title, labels and other keys are gone"
order: 33792
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:43:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:49:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:19:48Z
---
When a file is added on both sides, only the other side's body is kept in the merge comment: its title, labels and other keys are gone.

## What is wrong

The merge stops, but the text is in neither the file nor the merge comment. It covers cards, comments (with `ask`), attachments and relations; a relation has no body, so its whole copy is lost. Read from the no-base branch of `merge_doc`.

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622/a4c9ef60-8bf8-4b18-bd60-4f980181d021) on [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622). It queues after that card on the same script.
