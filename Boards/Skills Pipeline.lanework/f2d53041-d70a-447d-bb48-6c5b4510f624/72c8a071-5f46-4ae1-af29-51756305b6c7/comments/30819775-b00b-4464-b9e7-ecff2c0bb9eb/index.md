---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:32:57Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:32:57Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a comment on the key's line while the value is still open counts as inside the value; one line added to the body, nothing goes back through the gate**

- **Found on**: [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc). In `labels: [{text: a, # why` with the rest on the next line, the comment sits on the key's line and inside the value. `key_comment` returns nothing for it (read in `heal-board.py`), so it is neither carried nor, as this body reads, counted.
- **Approach**: "a comment on the `labels:` line" means one after the value has closed, or after a bare `labels:`. A comment on that line while a `[…]` or `{…}` is still open is inside the value: H07 to H14 record it with the `labels` lines, and H17 leaves the key alone. The same holds for the root `priority:` key. The body's Proposal gains this one line, and Verification one case for it.
- **Not**: a new ask. The ruling to record a comment before the rewrite already covers it, and this only says which comments are inside.
- **Split and order**: unchanged. The same line goes to [the app card for the comment change](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/7afbb903-c3ad-407c-9cf1-7075cf7384be), since the app's healer decides what the port copies.
- **Open calls**: none
- **Back if**: the app's healer carries such a comment on the key's line instead of recording it.
