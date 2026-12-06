---
schema: 1
kind: comment
created:  {at: 2026-12-06T18:28:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:28:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the merge driver and the heal's descriptor reader now read a quoted or spaced `modified` key like the validator does, merged to main as `e933222c` (reviewed as `cf78481a`).**

- **Evidence**: [counsel's plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711/8fc738cc-f5c8-4043-a526-665c579e36e5), [start record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711/16dd3d65-d95d-496f-bce5-26032ac52fdc). Red cases first (`0c471967`), then the fix (`e933222c`): one key rule in `lanework-merge.py` and `heal-descriptors.py`, a rules.md bullet, the docs and the README Sizes line. The independent reviewer approved at `cf78481a`; the scoped smoke run behind it passed 165.
- **Since the verdict**: the commits were cherry-picked onto the landing branch with their trailers stripped, so the shas differ from the reviewed ones; content is unchanged.
- **Not verified**: no single full run covers the final head. One full run on the landing branch at `fc30de7b` passed every section before `usage_guard` (no `not ok`) and then stopped there on a missing "exit 2" in a usage header; after the one-line header fix (`df48952f`) only `static,usage_guard,plugin,signature,import,run_lock,shape` were re-run (35 passed). Sections between were not re-run after that comment-only change. [the run log](attachments/ded02a2c-19e9-48f0-a274-66cc1e393f3d/blob.log)
- **Follow-ups**: a quoted `"title"`, `"rel"` or `"to"` key now reaches the unguarded read in another script (not changed here).
