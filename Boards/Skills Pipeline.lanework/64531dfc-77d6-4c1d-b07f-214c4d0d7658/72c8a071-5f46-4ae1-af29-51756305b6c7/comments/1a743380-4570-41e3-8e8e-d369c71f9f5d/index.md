---
schema: 1
kind: comment
in-reply-to: a464c387-29d1-4b9d-aebb-43ee52eef4cb
created:  {at: 2026-12-05T17:17:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-05T17:17:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**The question is what should happen to your notes when the board repairs a label list written the old way.**

- **The situation**: a card's label list can hold lines starting with `#`, which are notes to whoever reads the file. The app has a repair, called heal, that rewrites old-style label lists into the current style.
- **The problem**: the rewrite throws those notes away without saying so.
- **A**: copy the notes into a comment on the card first, then repair. Nothing is lost and the labels work again.
- **B**: leave that list unrepaired and say so. Nothing is lost, but its old-style labels stay unreadable until someone fixes them by hand.
- **C**: change nothing, and only document that notes are removed.
- **Recommended**: A.
- **The other question on this card** is still open too: whether the skills wait for the app to change its own healer first. It is separate, and you can answer it after this one.
