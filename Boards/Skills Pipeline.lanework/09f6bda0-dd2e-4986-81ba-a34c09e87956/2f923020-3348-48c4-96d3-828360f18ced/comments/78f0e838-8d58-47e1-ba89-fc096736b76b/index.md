---
schema: 1
kind: comment
created:  {at: 2026-12-08T13:56:20Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T13:56:20Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part 4's crash is fixed on bd5d0b59: scoped smoke passed, 120 checks. The reviewer is checking the fix.**

- A merged key the written form would reject is no longer written: the later side's lines stay and the earlier key goes into the merge comment.
- As a backstop, such a path is left unmerged and named, and the others still merge.
- The rebase wording is fixed; the rewritten bare values are listed under Limits.
- Speed: 300 cards resolve in about 110 s, the same as main, on a quiet machine.
- Still open: the question about a badly formed old version. The full suite has not run.
