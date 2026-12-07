---
schema: 1
kind: comment
created:  {at: 2026-12-07T12:50:01Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T12:50:01Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: build the whole v12 to v16 port in one card, starting from the app's script; one open call on what it is checked against.**

- **Decided**: v12 and v13 are in scope with v15 and v16. The app's heal fixtures are the contract. The unlanded docs guard is replaced by one sentence on older board copies.
- **Rejected**: replaying five version diffs onto the port.
- **Evidence**: the app's 176 fixture cases on throwaway copies: its own script passes all, the port at `main` fails 94. The app's v16 still writes a `#` straight after a comma into a key name.
- **Accepted limitation**: the effect on script writes through `lib.sh` is by reading, not run.
