---
schema: 1
kind: comment
in-reply-to: 9d340516-bf2f-44e3-89f4-b7f6ce442cde
created:  {at: 2026-12-02T00:38:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T00:38:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
It is new. No comment on any board in this repo carries an `ask` key, and the app comment schema does not name one.

What exists today is on the card, not the comment: `waiting: {for, since, comment}`, which points at the ask and is cleared when a person answers. The comment itself has nothing that says "this is a question", which is why the app reads the body to decide.

The new key borrows the `for` spelling from `waiting` so the two read alike. It is safe to add: the comment schema already allows extra keys, older app builds ignore it, and the app keeps unknown comment keys on every rewrite that was traced.

The composer question above is still open and this card stays blocked on it.
