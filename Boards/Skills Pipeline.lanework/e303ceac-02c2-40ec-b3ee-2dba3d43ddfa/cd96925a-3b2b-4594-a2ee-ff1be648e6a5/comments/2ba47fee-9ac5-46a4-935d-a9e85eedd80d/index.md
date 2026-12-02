---
schema: 1
kind: comment
created:  {at: 2026-12-02T01:47:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T01:47:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
START. Taken ahead of the two cards above it in Approved: the revert card has an ask out on whether to build it at all, and the guide stamp card is held for the guide version that carries the new format.

- **Plan**: fixer in a worktree on branch `migrate-skill`, then an independent reviewer, then the full smoke on merged `main`.
- **Spec**: this card, plus the conversion table and § The format on [One strict format for a question with options, agreed with the app](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/435d64a9-aaf4-4470-8896-888c416ca3c5) as it stands after the owner rulings of 2026-12-02 (the key alone is the handle, so the opening handles leave the body).
- **Old reading**: ported from the app source as it is today, pinned by before-and-after cases under `tests/fixtures/`.
- **Not in this card**: `post-ask.sh` and the lint writing or checking the key. Those are the format card.
- **Not run on any live board** by the build. Running it for real waits for an app build that reads the key.
