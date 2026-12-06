---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:25:10Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:25:10Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: body shaped, recommendation Build after the outer-keys change**

- **Claims checked on main `6966f0a5`**: reproduced on throwaway single-file cards, the validator passing each. A future stamp prints nothing under `{"at": ...}`, `{at : ...}`, `{by: {...}, "at": ...}`, a block `"at":`, a block `at :` and `waiting: {..., 'since': ...}`; the plain `since:` card prints `waiting.since`. Counsel's record holds as written; no claim found wrong.
- **Body**: the proposal follows counsel's plan: one `fm_key` rule in `top()` and the block branch, output unchanged, docs and smoke cases in the same change, lands after [the outer-keys change](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90) (main does not hold it yet).
- **Left out**: `lease.sh`, `post-comment.sh`, `post-ask.sh`, `lint-waiting-clears.sh`, `lint-leases.sh`, `arm-pass.sh` and `settle-question.sh` read an inner `at` only in the plain spelling (grep, not run). Named in the body; the note belongs on [the four readers of a comment's created key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99).
- **Open calls**: none. **Second label**: none.
