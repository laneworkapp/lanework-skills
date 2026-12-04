---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:25:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:25:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence (fixer), branch card/merge-ask, commits 3a2ec69e and 536c8181.

- FAIL-BEFORE (unchanged merge script, new row in place): `tests/merge-case.sh <dir> merge|rebase|nodriver` all exit 1 with `ask: the earlier key is not in the merge comment`. The later-key-kept assertion passed, so the loss is the silent drop the card names. Raw: before-merge.log, before-rebase.log, before-nodriver.log.
- PASS-AFTER: the same three modes exit 0. Raw: after-*.log.
- `tests/smoke.sh --only merge`: 19 passed, 0 not ok (`smoke: 19 passed (sections: merge)`). Population: the section's 19 cases include the merge, rebase and nodriver every-row runs. Raw: smoke-merge.log.
- check-refs: 282 references, 0 missing. check-sizes: 61 rows, 0 wrong (after the README fix; it was 1 wrong after the rules.md row).
- The repro is the new row on throwaway repos from mktemp: one ask with options A and B, one side adds C and rewords (earlier), the other sets `for: [bob, carol]` (later). Result: later `for` and the earlier side's body stay in the comment, the merge comment holds `for: anyone` and the C option line, the board validates.
- Not run: the full tests/smoke.sh (the lead's slot).
