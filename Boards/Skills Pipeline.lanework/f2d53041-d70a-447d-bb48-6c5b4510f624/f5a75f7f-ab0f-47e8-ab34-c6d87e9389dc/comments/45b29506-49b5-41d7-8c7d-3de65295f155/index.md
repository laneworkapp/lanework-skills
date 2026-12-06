---
schema: 1
kind: comment
created:  {at: 2026-12-06T03:37:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-06T03:37:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
Context from the fe2768fd build: `uncomment` in `lib.sh` lacks the closing-quote and closing-brace case (`"abc"#note`, a `#` straight after `}` or `]` in a multi-line flow value); the merge reader there is getting it. Check this card against that rule when it is built.
