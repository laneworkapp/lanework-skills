---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:35:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:35:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**Filed because the board takes in more cards than it closes, and most of them are one class: scripts reading YAML by hand.**

- **Evidence**: week of 2026-11-30, 152 cards created and 99 closed. 150 of the 152 were filed by agents, 139 of them on 2026-12-04 to 06, 77 from one session. Of 60 open cards, 28 are the two families listed in the body.
- **Evidence**: `lib.sh` is 1,219 lines and `heal-board.py` 2,032. Nine of 36 scripts match frontmatter keys with patterns of their own (grep for a key name after `^` under `skills/*/scripts`).
- **Decided**: fix the class. One reader and one refusal replace a fix per shape per script.
- **Rejected**: carrying on card by card. Each fix's review finds the next shape, so the queue grows as fast as it is worked.
- **Accepted limitation**: a board hand-edited into a valid but unusual shape is refused until the app rewrites it.
- **Reverses**: the counsel line "no refusal, read as the app does" on [f5a75f7f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc) and the bar "every spelling the validator passes" on [ed1f335f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24).

**Owner ruled off the board.** The trade-off put to the owner: a hand-edited unusual shape "gets refused until the app rewrites it, rather than handled". The plan put: file this card and rank it ahead of current work.

> go for it. i would imagine we'd want to prioritize those ahead of current work?

**Given**: chat, 2026-12-06. Placed in Shaping on that word, Urgent.
