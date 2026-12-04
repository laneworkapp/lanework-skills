---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**The fault holds: Trello comment rows carry `created` and no `modified`, and the app's importer leaves `modified` at the import time, so each dated comment reads as edited.**

**Decided**: a dated comment row gets `modified` equal to `created`, and `modified` joins the converter's columns. Done-when is checked against the CSV, not an app run.
**Rejected**: leaving `created` out so that both stamps come from the import time, because the thread is ordered by `created` and the Trello date is the content.
**Evidence**: A Trello export with one dated comment, converted under `mktemp -d`, gave a `created` cell and no `modified` column. Read in the app source: `CommentWriter` stamps both stamps at the mint instant, `LaneworkCSVImporter.apply` overlays only the row's keys, and `Comment.isEdited` compares the two dates.
