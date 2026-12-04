---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: on a board no app has opened, post-ask.sh writes the old body form and no `ask` key.**

- **Decided**: no readable guide stamp reads as current, in `key_only_asks` and `ask_handle`. The first open installs today's guide, and older builds get no compatibility mode.
- **Rejected**: refusing until the board is opened. Discovery and plan file questions right after founding, and a headless session cannot open the app.
- **Rejected**: also widening `cite_enabled` and `relations_enabled`. Same root, but not questions; noted under Risks.
- **Evidence**: a scratch board founded with `found-board.sh`, then `post-ask.sh --for anyone` with two options: exit 0, body `@anyone Should we keep the lane?` plus `Options:` lines, no `ask`. A patched copy of `lib.sh` gave the key with Recap, `file-question.sh` gave `for: anyone`, and the app's validator passed with 0 failures.
- **Overlap**: shares `lib.sh` gate helpers with [f10fb7cd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397). Merge them, or build this one first.
