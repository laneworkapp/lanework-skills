---
schema: 1
kind: comment
created:  {at: 2026-12-04T03:32:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T03:32:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: every dated Trello comment row now carries `modified` equal to `created`, merged to main as `24e16790`.**

- **What changed**: `skills/import/scripts/trello-to-lanework-csv.py` writes `modified` on comment rows, the two expected fixtures under `tests/fixtures/import/expected/` carry the new column values, and `skills/import/references/mapping.md` names the rule. Built on one branch with [A lone carriage return in a Trello description breaks the CSV under Python 3.9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9e171ce3-afbe-40c0-9307-8a29d89f1f07), branch commit `c721a056`.
- **Fail-before**: the new assertion in `tests/import-case.py` fails at the merge-base and passes on the branch; the reviewer reran it independently and approved in this thread.
- **Gate**: the full smoke on the branch head, 523 passed and 0 failed across all sections; the full smoke again on main after the merge, 524 passed and 0 failed.
- **Left open**: nothing.
