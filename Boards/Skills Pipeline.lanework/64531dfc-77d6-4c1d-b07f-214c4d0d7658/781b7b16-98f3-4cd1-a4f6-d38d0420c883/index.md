---
schema: 1
kind: card
title: "Filing scripts stamp label values the board does not define"
order: 36864
labels:
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-06T01:57:33Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:03:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:33:48Z
---
`file-ticket.sh`, `file-record.sh` and `file-question.sh` write their own label values onto a card without looking at the board's label definitions.

## Reproduce

On throwaway boards at `8197922a`:

- Plan board whose `ticket` kind lists `Interview` in place of `Grilling`: `file-ticket.sh --type grilling` stamps `Grilling`.
- Discovery board whose `record` kind lists `Architecture` and `Product`, and whose `status` kind lists `live`: `file-record.sh --record ADR` stamps `ADR` and `accepted`.
- Discovery board with no `round` kind: `file-question.sh` stamps `Round 1`.

Each files the card with no warning.

## Where

The values are in `file-ticket.sh` and `file-record.sh`, and in the card templates `ticket-card.md`, `record.md` and `question-card.md`.

Source: [the inventory](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa), rows 31 to 35 of its table.
