---
schema: 1
kind: card
title: "Empty ruling or resolution input is written and the card moves"
order: 2048
created:  {at: 2026-12-08T18:09:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T18:09:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Settling a question or resolving a ticket with empty input writes an empty section and still reports success.**

If the command feeding `--ruling` or `--resolution` fails and sends nothing, `settle-question.sh` and `resolve-ticket.sh` write an empty `## Ruling` or `## Resolution`, exit 0 and move the card. Example: `false | settle-question.sh … --ruling /dev/stdin`.

Older than the shared-reader work (same behavior before it). Found in review: lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced/467a031c-c75b-4fdf-902d-33909b617bc9

Wanted: empty or whitespace-only input is refused, nothing written.
