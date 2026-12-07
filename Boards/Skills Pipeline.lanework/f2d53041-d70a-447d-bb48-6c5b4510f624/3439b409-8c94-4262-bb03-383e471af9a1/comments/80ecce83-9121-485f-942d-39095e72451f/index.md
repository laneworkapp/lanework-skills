---
schema: 1
kind: comment
created:  {at: 2026-12-07T04:37:03Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:37:03Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Still open** after part 2 of [the one-reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) (`8444832f`), rechecked on throwaway boards.

Script writes are fixed: every shape is refused as `bad-escape`. Left: `heal-board.py` still decodes loose `\u` shapes into other characters and tracebacks on `\uZZZZ`; the reader in `ask-key.py`, and its copy in `frontmatter.py`, accept short escapes across a line end.
