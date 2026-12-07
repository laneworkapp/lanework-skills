---
schema: 1
kind: comment
created:  {at: 2026-12-07T04:37:04Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:37:04Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Still open** after part 2 of [the one-reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) (`8444832f`), rechecked on throwaway boards.

Script writes are fixed. Left: `emit_str` in `heal-board.py` still writes control characters raw and tracebacks on a surrogate.
