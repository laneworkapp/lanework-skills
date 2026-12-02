---
schema: 1
kind: comment
in-reply-to: 060e59ea-c8cf-4dc5-904b-e152230ad44c
created:  {at: 2026-12-02T01:42:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T01:42:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
All four recorded. The card body now carries them as rulings and nothing on it is open.

1. **No composer control.** A question typed in the app is a plain comment with no buttons. Questions with buttons come from agents, through the key.
2. **The key alone is the handle.** The skills write `ask.for` and put no handle in the body. The app shows who is asked from the key.
3. **The app handles a malformed question. The skills get a check that stops one from being written.** `lint-ask.sh` checks the key against every rule in § The format before `post-ask.sh` writes anything, and the sweep runs the same check over questions already on a board, so one written by hand is reported too. The board validator is the second net.
4. **0.13.0 waits** for this format. So [Every ask leads with a handle again: revert the handle-free default](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9809ff82-d5fb-4582-b517-3d0454b653a5) is no longer needed: this card replaces the rule it would have restored. It sits in Proposed, which is yours to move it out of.

One detail that follows from ruling 2 and is now in the conversion table: the migration also removes the handles that open an old question, since the app will show them from the key and they would otherwise appear twice.

This card moves to Proposed for your review. The app session is told.
