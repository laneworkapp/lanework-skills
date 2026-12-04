---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:24:41Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:24:41Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan and evidence: actor-sentence wording in the dry run** (built with [534b76df](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676) on branch `card/heal`, commit 2af2e307 plus a README word-count commit)

- Plan: add `opens_with_markup(body)` to `heal-descriptors.py`; `insert_after_first_sentence` and the `insert-actor` detail in `find_changes` both use it. Detail text is outside the digest (the digest hashes where, code and new body), so an earlier dry run's digest still matches.
- Smoke: new case in section `lane_actors`, built on a fresh board (Ideas heading, Issues list, Tasks quote; separate board with a prose Tasks body).
- FAIL-BEFORE (merge-base 550aedc4, `bash tests/smoke.sh --only lane_actors`, 15 ok then fail): `lane Issues: insert-actor customised: add "..." after its first sentence`, want `above the body`.
- PASS-AFTER: `smoke: 26 passed (sections: lane_actors)`; scoped `lane_actors,heal_descriptors,heal_board,headers,cite_as,plugin`: 68 passed. Rounds 1 and 2 pass unedited. check-refs 0 missing, check-sizes 0 wrong.
- A first commit had a name clash (`outside` shadowed the helper function) that failed `heal_descriptors`; caught by that section and fixed before the final commit.
- Raw output: scratchpad build/heal (before.txt, after.txt, scoped.txt).
