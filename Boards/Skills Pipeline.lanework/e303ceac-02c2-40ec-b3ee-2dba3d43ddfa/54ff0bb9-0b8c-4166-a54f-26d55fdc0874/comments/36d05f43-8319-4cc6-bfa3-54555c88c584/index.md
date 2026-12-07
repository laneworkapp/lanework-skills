---
schema: 1
kind: comment
created:  {at: 2026-12-07T11:52:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:52:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: Drop, this card duplicates an Approved one.** Body rewritten.

- **Evidence**: [the Approved card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e77bd2f7-4fe5-43cc-8264-cb30c9e2676f) covers the same line, the helper, the fail-before and the reason `set -e` lets it pass. Its counsel record already binds the fix.
- **Claims wrong**: `has_bom` is defined in `lib.sh`, not nowhere. Line 6540 is the unmerged part 3 branch; `f1e369e9` and `main` have the call at 6515.
- **Checked**: a throwaway script under `set -euo pipefail` ran past a missing command left of `&&`.
