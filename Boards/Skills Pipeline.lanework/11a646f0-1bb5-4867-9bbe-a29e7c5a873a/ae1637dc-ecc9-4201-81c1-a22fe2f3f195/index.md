---
schema: 1
kind: card
title: "Restamps miss spaced or quoted order and modified keys that the readers accept"
order: 2048
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T17:10:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T17:10:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Scripts that rewrite a ticket or card still miss a spaced or quoted `order` or `modified` key that the readers now accept.

## What is wrong

- The restamp in `resolve-ticket.sh`, `settle-question.sh` and the other restamp programs matches only `^order:` and `^modified:`. A file written `modified : …` keeps its old line and gets no new stamp. Reasoned from the code, not run.
- `resolve-ticket.sh` appends a `--resolution` file with CRLF line ends as written, which mixes line ends in the ticket.

## Proposal

Give the restamps the same key rule as the readers, and strip carriage returns from an appended file.

## Source

Notes from the build and review of [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2).
