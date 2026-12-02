---
schema: 1
kind: comment
created:  {at: 2026-12-01T21:44:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T21:44:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
START: building in a worktree on branch `unmarked-handle-free`, fixer then an independent reviewer, then the full smoke on merged `main`.

- **Approved by the owner move** into Approved on 2026-12-01.
- **Depends on** `lint-ask.sh --shape` and `handle_free_enabled`, both on `main` since `78a942df`.
- **Open beside this card**: the owner wrote on the app board that the skills should keep addressing asks to a handle. Whether the skills keep writing handle-free asks is still to be ruled. This card stands either way while the lint recognises a handle-free question: the checks should see one that an agent or a person wrote without a mark.
