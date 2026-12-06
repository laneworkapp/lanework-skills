---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:23:14Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:23:14Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: the dead virama clause is gone, one commit; nothing changes.**

- **Commit**: a80eefd3 on `build-migrate-pair`. `inexact()` lost the `combining(c) == 9` clause; its docstring names the virama under what `extends()` accepts.
- **Measured**: old and new `inexact()` compared over all 1114112 code points, 0 differences, on Python 3.14.6 (69 of class 9) and 3.9.6 (61). No file under `tests/fixtures/migrate/` changed.
- **Run**: the pair's one scoped run, `static,migrate,label_kinds,usage_guard`, at 3b270f68: 48 passed, `label_conjunct_long` unchanged. Output on the refusal-leftovers card.
