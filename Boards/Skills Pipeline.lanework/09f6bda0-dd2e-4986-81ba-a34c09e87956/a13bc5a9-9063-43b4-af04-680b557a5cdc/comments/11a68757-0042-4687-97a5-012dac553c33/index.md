---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:23:54Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:23:54Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: smoke cases first and red, then the `lib.sh` guard, its call in `post-ask.sh`, the restamp's failure branch and the docs, on `fix-utf8`.**

- **Cases**: one block in `sec_post_comment`, after the LF fence case.
- **Run**: `post_comment` for red and green; the full run the `lib.sh` change owes is the lead's.
