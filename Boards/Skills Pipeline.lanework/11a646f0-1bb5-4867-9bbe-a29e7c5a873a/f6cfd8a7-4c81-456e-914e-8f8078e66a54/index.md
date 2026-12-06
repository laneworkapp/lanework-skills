---
schema: 1
kind: card
title: "The merge pass's lane and board loop removes the other side's change and drops a loss text"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:50:47Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:50:47Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The merge pass can drop one side's change to a lane or board file, and can report a copy that is nowhere.

## What is wrong

Both read from the loop over lane and board files in `cmd_resolve` (`skills/merge/scripts/lanework-merge.py`), not run.

- A path with no "ours" side is removed. A lane or board file deleted on our side and changed on theirs loses their change, with only a "leftover" report line. The reverse (ours changed, theirs deleted) keeps ours.
- The loop keeps each loss's line and drops its text. A lane or board with no base (added on both sides under one id) or frontmatter that does not read still gets a text back, so the line says the copy "is below" and it is nowhere.

Once [the lane spelling card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd) lands, a trashed lane in any spelling takes this loop too.

## Order

After the batch with that card: same script and test section. `merge/references/rules.md` states the delete rule for cards only, so shaping may surface that as an open call.

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd/363cff70-9558-4b7f-a8cf-65e1fc972aba).
