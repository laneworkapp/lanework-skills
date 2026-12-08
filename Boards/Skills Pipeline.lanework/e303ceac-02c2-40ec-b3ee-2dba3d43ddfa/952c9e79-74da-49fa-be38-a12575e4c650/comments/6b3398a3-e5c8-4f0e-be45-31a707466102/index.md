---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Both private comment-stripping rules are gone, and the shapes they got wrong are now refused, main at dd14bb2e.**

- `grep -rn 'uncomment\|COMMENT_RULE_PY' skills tests`: no hits.
- `[{"text":#why\n a}, x]`: `quoted-key`; `{'a':#w}`: `single-quoted`; `[{a}:#w]`: `unreadable`.
- Block scalar: `block-scalar`; multi-line plain value with a quoted ` #`: `comment`.
- Each: merge driver exit 1, ours kept.
