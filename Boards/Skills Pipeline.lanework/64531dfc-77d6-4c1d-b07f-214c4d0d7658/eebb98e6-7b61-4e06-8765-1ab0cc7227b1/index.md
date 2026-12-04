---
schema: 1
kind: card
title: "Imported Trello comments would all show as edited"
order: 18432
labels: [{text: "import", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:42:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:12:08Z
---
## What is wrong

The Trello converter emits a comment's `created` and no `modified`. The app's importer stamps both at import time and then overlays only the row's `created`, so `modified.at` is the import time and differs from `created.at`. The schema says that difference is the whole of the edited indicator. From reading the importer; the app was not run.

## Repro

Convert the Trello fixture and read the comment rows: `created` is set, `modified` is absent. Then follow `CommentWriter.swift:410-411` and `LaneworkCSVImporter.swift:355`.

## Files

- `skills/import/scripts/trello-to-lanework-csv.py`, `skills/import/references/mapping.md`
- App side: `Schema/1/comment.json:22`

## Done when

Comment rows carry `modified` equal to `created`, `mapping.md` says so, and an import in the app shows no edited mark (checked by the owner or in a build). Same check for the Obsidian converter if it emits comments.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
