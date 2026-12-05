---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:56:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T15:56:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: tests in their own commit, red, then the readers, then the inventory rerun.**

- **Where**: branch `fix-readers`, after [50f76617](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093).
- **Readers**: one awk key and line-end rule shared by `fm_value`, `fm_last` and `fm_title`; the Python `fm_value` mirrors it, first-wins.
- **Refusals**: one CR guard beside `bom_free`, used by `resolve-ticket.sh` and `settle-question.sh` ahead of the first write.
