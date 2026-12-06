---
schema: 1
kind: comment
created:  {at: 2026-12-06T18:28:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:28:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the `waiting` and `claimed` keys are matched in any spelling the validator passes, in ten places, merged to main as `0f1c2bee` (script fix `5035be1c`, reviewed as `c1ad9afa`).**

- **Evidence**: [counsel's plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24/7553a5eb-684d-4c09-99c4-745bda588fd1), [shaped proposal](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24/c7af02e6-47e7-4efb-8c36-27902d703694), [start record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24/eae4bff2-9341-4cac-9510-080c76159832). Red smoke first (`2f2548d5`), the fix (`5035be1c`), then section-level cases and a de-duplicated plan block (`8ef71801`, `0f1c2bee`). The independent reviewer approved the script fix at `c1ad9afa`.
- **Since the verdict**: round 2 changed the smoke cases after review; those changes were not re-reviewed, only checked red on main and green on the branch by the fixer's runs. Commits were cherry-picked with trailers stripped, so shas differ.
- **Not verified**: no single full run covers the final head: the run at `fc30de7b` passed every section before `usage_guard` and stopped there; after the comment-only header fix (`df48952f`) seven sections were re-run (35 passed), not the ones between. [the run log](attachments/efcccdf9-b063-4b70-a406-89571fe6fba1/blob.log)
- **Follow-ups**: `lint-stamps.sh` and `migrate-asks.py` still match these keys in plain form; their tests are plain too. To be filed as Issues.
