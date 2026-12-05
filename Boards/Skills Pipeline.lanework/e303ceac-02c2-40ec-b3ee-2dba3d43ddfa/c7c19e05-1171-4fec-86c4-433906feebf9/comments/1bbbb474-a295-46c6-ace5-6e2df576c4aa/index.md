---
schema: 1
kind: comment
in-reply-to: c54a5a40-4dd5-4700-8e3f-b969e5b83db1
created:  {at: 2026-12-05T12:37:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T12:37:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Counsel's replacement-check ruling is applied on branch `roles` at `bd2ad6e`; scoped checks are green.**

- **Applied**: `counsel.md` § Check When line, the clause on the check line of `counsel-prompt.md`, the roster's spawned-by cell, README sizes. No docs change.
- **Evidence**: reference check 309 references, 0 missing; size check 65 rows, 0 wrong; smoke `static,versions` 11 passed; 0 added lines with the link scheme or a card id. Full smoke not run.
- **Walk-through, bounced card** (reasoned): the replacement learns from the session's prompt that it is for the check alone, and the check line sends it past stay-in, recusal and the decision record to the CHECK record.
- **Accepted limitation**: the check line sits below the stay-in step in the template, so this relies on the prompt being read whole before acting.
