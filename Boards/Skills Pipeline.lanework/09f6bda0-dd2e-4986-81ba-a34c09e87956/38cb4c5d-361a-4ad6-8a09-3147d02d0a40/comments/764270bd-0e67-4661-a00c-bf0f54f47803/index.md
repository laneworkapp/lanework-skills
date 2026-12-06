---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:45:05Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:45:05Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: one commit holding the pinning smoke case, the one word, the dead `guide_words` branch and its docs row.**

- **Decided**: the new case is one block in `sec_lint_ask` after the numberless-guide case, with its own `ok` line.
- **Decided**: one commit, as the counsel record binds, so no separate test-only commit. The case pins current behavior: it passes on unchanged source, and fail-before is by mutating `guide_absent` on a scratch copy.
