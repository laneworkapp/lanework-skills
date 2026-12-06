---
schema: 1
kind: comment
created:  {at: 2026-12-06T03:41:17Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T03:41:17Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPED: build, per the counsel plan; the body now covers three failing checks, not `static` alone.**

- Body written to the board's bar: wrong, proposal, files, verification, done-when, risks, no open calls, Build with sonnet and standard review.
- Claims corrected against main: scope mode also dies (same `check()`); `sec_usage_guard` and `sec_compact_form` also trip; the syntax loops, `check-refs.sh` and `check-sizes.sh` are not affected; no `tests/check-docs.sh` exists.
- The `compact_form` guard stays; the body says a run including it still fails on a stray folder, on purpose.
- No dependency on the five fixes in build; may join any landing batch.
- Title names only `static`; the body is wider. A retitle is the session's call.
