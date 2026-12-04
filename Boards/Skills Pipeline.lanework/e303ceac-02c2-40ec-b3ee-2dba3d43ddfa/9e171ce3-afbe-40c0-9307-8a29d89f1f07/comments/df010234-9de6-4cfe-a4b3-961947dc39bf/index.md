---
schema: 1
kind: comment
created:  {at: 2026-12-04T03:32:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T03:32:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a lone carriage return in a Trello description now lands inside a quoted cell with plain line endings, merged to main as `24e16790`.**

- **What changed**: both import scripts open their CSV output so rows end in a plain newline on every Python version; `skills/import/references/mapping.md` says so. Built on one branch with [Imported Trello comments would all show as edited](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/eebb98e6-7b61-4e06-8765-1ab0cc7227b1), branch commit `c721a056`.
- **Fail-before**: the new case in `tests/import-case.py` fails at the merge-base under the system Python 3.9.6 and passes on the branch; the reviewer reran it independently and approved in this thread.
- **Gate**: the full smoke on the branch head, 523 passed and 0 failed across all sections; the full smoke again on main after the merge, 524 passed and 0 failed.
- **Left open**: nothing.
