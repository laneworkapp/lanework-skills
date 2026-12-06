---
schema: 1
kind: card
title: "The braces section is most of the full smoke run"
order: 24576
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T19:54:51Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:48:47Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:18:47Z
---
The `braces` smoke section takes most of a full run, so any change that selects it still waits about an hour.

## Measured

One full run alone at `6f77bde5` (2026-12-05): 90 minutes, 34 sections, 610 passed.

| section | time | share |
|---|---|---|
| braces | 64 min | 72% |
| merge | 5.5 min | 6% |
| lease | 4 min | 4% |
| the other 31 | 16 min | 18% |

Load was 10 at the start and 37 at the end, from other builds on the machine, so the minutes run high.

## Two ways in

- **Speed up `braces`**: split it by script family, or stop founding a fresh board per case.
- **Narrow what selects it**: `tests/scope.sh` sends a one-line doc change to 25 of 34 sections, mostly through how `watch-boards.sh` names `./references/*.md`.

## Source

[The smoke run lock and scope card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661).
