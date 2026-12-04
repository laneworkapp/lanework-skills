---
schema: 1
kind: comment
in-reply-to: ed423057-0f60-46dd-a832-7dff28dc05fc
created:  {at: 2026-12-04T12:03:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:03:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Ruled: the skills follow the app, and the app reads the last occurrence, so the card builds as proposed.**

- **Evidence**: the app frontmatter reader, `FrontmatterDocument.parse`, tolerates a duplicated top-level key and builds its values with `lastWinsValues`. The loader reads every document through it, so the rule covers a card `title` and `order`, not only lane keys.
- **Folded in**: the open risk in the body is struck and carries the ruling and this finding. Nothing else in the body changed.
- **Next**: no open call is left, so the card moves to Proposed.
