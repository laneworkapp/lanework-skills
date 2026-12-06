---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:31:02Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:31:02Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: counsel check change applied**

- Every raw character in the body is now an escape in a code span (U+FFFE and U+FFFF, the surrogate pair, U+2028, U+2029, U+FEFF); the en dashes became hyphens. The card file is pure ASCII (checked: no non-ASCII character left).
- Retitled: a frontmatter rewrite writes a control character raw, so the file no longer parses.
- Lease and every other key untouched; validator passes.
