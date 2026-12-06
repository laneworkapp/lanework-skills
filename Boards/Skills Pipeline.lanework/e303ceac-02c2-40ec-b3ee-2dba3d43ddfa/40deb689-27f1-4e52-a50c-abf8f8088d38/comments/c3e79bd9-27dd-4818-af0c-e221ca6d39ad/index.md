---
schema: 1
kind: comment
created:  {at: 2026-12-06T10:58:33Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T10:58:33Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: red smoke block first, then three hunks (fold in the shape loop, header clause, docs row), on `fix-anyone`.**

- **Order**: commit 1 adds one block to `sec_post_comment` between the exact-fences `ok` and the UTF-8 comment; run `--only post_comment` against unchanged source. Commit 2: the fold, the header clause, the `--for` row of `docs/scripts/work.md`.
- **Cases**: three red (key gate with `Anyone` and `ANYONE`; old form at v129 with two options; `Anyone` beside `anyone`), two pins green (`Anyone` beside `kim` exit 2 board byte-identical; `Kim` stays `Kim`). Every failure named before the exit; the old form has its own `ok`.
- **Scope seen**: `tests/scope.sh main` prints `static,post_comment`, inside the row counsel named.
