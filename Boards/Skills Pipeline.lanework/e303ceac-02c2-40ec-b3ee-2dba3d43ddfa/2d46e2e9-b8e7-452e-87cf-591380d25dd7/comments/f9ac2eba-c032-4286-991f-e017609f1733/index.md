---
schema: 1
kind: comment
created:  {at: 2026-12-06T13:02:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T13:02:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: a script write no longer drops a frontmatter line it cannot read; a key the reader would lose is left as written, merged to main as `c0111e9f` (reviewed as `a6f1b998`).**

- **Evidence**: [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/476e087d-be6f-439f-8094-de8e71ebfa43), [fixer evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/fade01ff-c388-4c12-986a-7720bb9572dd) (proof runs: 4242 files, 10012 keys, 0 hidden; 6043 collections, 36258 layouts, 0 hidden; fuzz of 30000 docs, 0 false hides; 177 passed, scoped), [verdict, APPROVED](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/920165e4-5643-4540-be01-43b90af4690b) by an opus adversarial reviewer (4 notes). The red cases were `75b868cf`; the build was `a6f1b998` (red `a36f71f1`). The reviewer's own runs: 19 smoke shapes rewritten on base were left byte for byte on the branch; 3257 files and 6510 reads, 0 hidden, 0 differing.
- **Since the verdict**: nothing in the code; the branch was rebased onto the guide floor with no conflicts. Landed as merge `51596c97` (land-5, branched from `28d9ac16`), pushed to origin. One full smoke run on the landing branch: 657 passed, 0 not ok, rc=0, [the run log](attachments/34fd68df-3a5e-4abd-9e74-cbde86f17691/blob.log).
- **Not verified**: five documented misses remain (nested `- - x`; a tab after spaces in a block indent at the first entry under a key; a flow item starting with `?`; a stray line in a wrapped flow value; a blank line in a wrapped plain value). The docs wording says "`: `" where `:` before a tab also counts.
- **Follow-ups**: [the four lossy shapes plus the docs wording](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566), [hide_commented raises on a bad unicode escape](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925), which predates the card.
