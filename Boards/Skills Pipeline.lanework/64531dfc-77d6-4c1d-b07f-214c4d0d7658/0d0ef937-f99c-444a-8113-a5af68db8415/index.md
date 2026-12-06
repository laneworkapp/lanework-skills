---
schema: 1
kind: card
title: "heal-descriptors adds a second Agent lanes bullet beside a renamed one"
order: 37888
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:57:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:03:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:33:45Z
---
`heal-descriptors.py` recognises the permission bullet only by its `- **Agent lanes**` opening, so a board that renamed it ends up with two.

## Reproduce

On a throwaway pipeline board at `8197922a`, rename the bullet to `- **Unasked lanes**` and run `heal-descriptors.py <board> --apply --model m`. The run reports `insert-permission`, and the sheet then holds both bullets with the same text.

## Where

`skills/heal/scripts/heal-descriptors.py`, `PERMISSION_MARK`.

Source: [the inventory](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa), row 43 of its table.
