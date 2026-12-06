---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:32:58Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:32:58Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a comment on the key's line while the value is still open counts as inside the value; one line added to the body, nothing goes back through the gate**

- **Found on**: [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc). In `icon: {glyph: star, # why` with `tint: x}` under it, the comment sits on the key's line and inside the value. `key_comment` returns nothing for it (read in `heal-board.py`), so it is neither carried nor, as this body reads, counted.
- **Approach**: under What counts, "a comment on the line of a key that stays" means one after the value has closed, or after a bare `key:`. A comment on that line while a `{…}` or `[…]` is still open is inside the value: recorded on a card's documents, and holding the repair back with a skip on a board or a lane. The body gains this one line, and the two-line `icon` case in Verification already tests it.
- **Not**: a new ask. The ruling on [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7) already covers it, and this only says which comments are inside.
- **Also**: the brace-value card's reading now treats a `#` straight after `{`, `[` or `,` as a comment and refuses a plain value holding a colon and a blank inside `{…}`. This body follows that reading and needs no change for it.
- **Split and order**: unchanged. The same line goes to [the app card for the comment change](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/7afbb903-c3ad-407c-9cf1-7075cf7384be).
- **Open calls**: none
- **Back if**: the app's healer carries such a comment on the key's line instead of recording it or holding back.
