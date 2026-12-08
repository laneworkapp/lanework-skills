---
schema: 1
kind: comment
created:  {at: 2026-12-08T13:24:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T13:24:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: new boards' Approved lane now says a card with an unruled open call is asked on, not built. Merged to main as 1f07133e.**

- **Change**: one sentence in the lane template; the heal recognises the released 0.15.0 body and replaces it. Owner-edited bodies are left alone.
- **Evidence**: the builder's scoped smoke, 598 passed on f820e8cf; scenario 08 8/8 before and 8/8 after, so no measured difference. check-refs and check-sizes pass on the merge.
- **Review**: the session read the whole diff; no findings.
- **Differs from the card**: before the change the heal would read the released body as current, not customised (reasoned, not run).
- **Owed**: the full suite on main (GitHub runs it on this push); a changelog entry at release.
