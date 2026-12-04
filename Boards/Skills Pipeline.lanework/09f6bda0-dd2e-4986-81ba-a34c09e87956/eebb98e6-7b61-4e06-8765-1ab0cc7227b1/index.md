---
schema: 1
kind: card
title: "Imported Trello comments would all show as edited"
order: 4096
labels: [{text: "import", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:40Z
---
This card makes the Trello converter give each dated comment a `modified` equal to its `created`, so the app does not mark every imported comment as edited.

## What is wrong

The Trello converter writes a comment row's `created` and no `modified`. The app's importer mints each comment with both stamps at import time (`CommentWriter.swift`), then lays the row's values over them (`LaneworkCSVImporter.apply`). So `created.at` becomes the Trello date and `modified.at` stays the import time. `Comment.isEdited` (`Storage/CommentThread.swift`) is `modified != created`, so every dated comment reads as edited. This is traced in the app source, not run in the app. An undated comment is not affected, because both of its stamps are the same mint instant.

## Repro

Convert a Trello export under `mktemp -d` that has a `commentCard` action dated `2026-11-01T10:00:00.000Z`. The comment row has `created` = `{"at": "2026-11-01T10:00:00Z"}`, and `board.csv` has no `modified` column.

## Proposal

Where the converter sets a comment row's `created`, it sets `modified` to the same cell. `modified` joins `COLUMNS` right after `created`. Columns are written only when used, so a board with no dated comments keeps its header. `modified` is a comment column in the app's CSV schema, because the schema is built from `comment.json`, which has the key.

The Obsidian converter writes no comment rows, so it is unchanged.

## Files

- `skills/import/scripts/trello-to-lanework-csv.py`: `COLUMNS` gains `modified`, and the comment row gets `row["modified"] = row["created"]`.
- `skills/import/references/mapping.md`, Trello table, `commentCard` row: `created` and `modified` = `{"at": its date}`.
- `tests/fixtures/import/expected/trello.csv` and `trello-attachments.csv`: regenerated with `import-case.py --update`, with the diff read so that only the new column changed.
- `tests/import-case.py`: one assertion, below.

## Verification

- `import-case.py`: on the default Trello run, every comment row with a `created` cell has an identical `modified` cell. `must_be_valid` passes, and it already allows `modified` on a comment row.
- `tests/smoke.sh` passes under `/usr/bin/python3` and the PATH's `python3`.

## Done when

- Every Trello comment row that carries `created` carries the same `modified`.
- `mapping.md` says so.
- The expected CSVs differ from before only by the `modified` column.

## Risks

- The no-edit result rests on reading `LaneworkCSVImporter.apply` and `Comment.isEdited`. It has not been seen in an app build. If an owner import ever shows the edited mark, that is the place to look.
- An app build older than the `modified` CSV column would refuse the column. The checker ships with the column set from the schema, so a build that reads `created` reads `modified` too.

## Recommendation

Build, together with [9e171ce3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9e171ce3-afbe-40c0-9307-8a29d89f1f07): both change `trello-to-lanework-csv.py`, `mapping.md` and `import-case.py`, and the expected CSVs are regenerated once.
