---
schema: 1
kind: card
title: "Decide whether lane titles stay the contract or boards declare lane roles"
order: 1024
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:57:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:57:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The skill scripts depend on lane titles, label values and text markers that no schema documents, and a board that renames one can be acted on wrongly without a word.

## What is there

[The inventory](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371) read `8197922a`: 69 names over 36 scripts. On a renamed or respelled name, 18 rows act wrongly, 28 skip silently, 22 refuse or say so, and one splits. [The record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa) holds the table and the runs.

Worst cases:

- A renamed `Approved` or `Frontier` lane drops a start check.
- A renamed `Done` lane puts finished cards back into the watch.
- A renamed `Resolved` lane makes every ticket dependency read as open.

## Two directions

- **Titles stay the contract**: the names are kept in one place and documented, and a renamed lane is unsupported. Most rows then stop being faults.
- **Boards declare lane roles**: scripts find a lane by its declared role, so titles are free. Needs a place to declare roles and a path for existing boards.

## Out of this card

Faults that stand under either direction are filed in Issues.
