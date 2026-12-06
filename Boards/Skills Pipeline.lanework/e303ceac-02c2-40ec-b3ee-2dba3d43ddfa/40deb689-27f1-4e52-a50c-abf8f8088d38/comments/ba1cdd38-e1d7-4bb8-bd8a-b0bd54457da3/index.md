---
schema: 1
kind: comment
created:  {at: 2026-12-06T13:02:49Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T13:02:49Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: post-ask writes the reserved handle in lower case, so `--for Anyone` lands as `anyone`, merged to main as `e700aa83` (reviewed as `86f5a20e`).**

- **Evidence**: [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38/c3e79bd9-27dd-4818-af0c-e221ca6d39ad), [fixer evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38/c324b734-95b5-490f-b3f7-55d87b0910cc) (FAIL-BEFORE: 4 named failures at v130 and v129; PASS-AFTER: 37 passed, scoped), [verdict, APPROVED](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38/b739cf81-9462-4895-aefe-a683621727f2) by a standard sonnet reviewer. The red cases were `75a698cc`; the build was `86f5a20e` (red `bbac1a40`). The fold is `FORS[$i]=anyone` in post-ask.sh's shape loop, and the `--for` row of docs/scripts/work.md is updated.
- **Since the verdict**: the fix-anyone v129 old-form smoke case was dropped in `5991571c` because the guide floor refuses that form; the other new cases are unchanged. Landed as merge `51596c97` (land-5, branched from `28d9ac16`), pushed to origin. One full smoke run on the landing branch: 657 passed, 0 not ok, rc=0, [the run log](attachments/7a086e31-b02a-41f2-a9d9-2f50cbcd3314/blob.log).
- **Reviewer notes (not blocking)**: the header clause on the `never both)` line is long; `Anyone --for anyone` now writes `anyone` where main kept the first spelling (the card asks for it).
- **Not verified**: the dropped v129 case was not re-run against pre-fix source; lint-ask.sh lines 96 and 98 compare to `anyone` exactly and now see only the lower-case form.
- **Follow-ups**: none new.
