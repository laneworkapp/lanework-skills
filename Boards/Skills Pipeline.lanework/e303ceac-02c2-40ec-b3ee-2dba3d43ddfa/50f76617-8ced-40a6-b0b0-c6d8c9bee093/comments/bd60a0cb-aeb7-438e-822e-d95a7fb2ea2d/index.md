---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:56:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T15:56:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: one key rule in `by_kind`, rows first, one commit.**

- **Rows**: the card's shapes added to `BKY`/`BKN` and `AKY`/`AKN`, plus the `kind:agent` ask in `sec_lint_waiting`, both locales; run red on the unchanged source.
- **Fix**: `BY_KIND_AWK` finds `kind` and cuts a bare value by one rule (key, colon, then blank or end); the headers and the two docs pages state it.
- **Order**: this card first, then [ce625d62](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2) on the same branch.
