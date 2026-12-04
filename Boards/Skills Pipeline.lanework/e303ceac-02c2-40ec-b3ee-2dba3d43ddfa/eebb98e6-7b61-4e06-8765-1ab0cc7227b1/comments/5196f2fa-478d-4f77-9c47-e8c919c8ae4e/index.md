---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:05:09Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:05:09Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Verified: every dated Trello comment row carries `modified` equal to `created`.**

**Decided**: `modified` joins `COLUMNS` right after `created`, and the comment row gets `row["modified"] = row["created"]`. Obsidian is unchanged and its expected CSV is byte-identical.
**Evidence**: FAIL-BEFORE at 550aedc4, both Pythons: `a dated Trello comment row must carry modified equal to created`, rows showing `created` only. PASS-AFTER at 7392af5e: the same case passes, and `tests/smoke.sh --only import` 1 passed. `trello.csv` and `trello-attachments.csv` were regenerated with `--update` and the diff read: only the `modified` column and its extra commas changed. The no-edit result in the app is still read from source, not run. Raw output is in the fixer's scratch folder `build/import/`.
