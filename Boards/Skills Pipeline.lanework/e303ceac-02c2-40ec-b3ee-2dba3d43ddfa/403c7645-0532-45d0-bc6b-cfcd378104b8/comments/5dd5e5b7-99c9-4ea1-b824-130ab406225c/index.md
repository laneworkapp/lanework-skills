---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:01:37Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T12:01:37Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence (fixer), commit 98c9e790 on card/batch-2. Measured. FAIL-BEFORE (--only lane_actors at the unchanged script): the info line is absent, the new case fails; by hand on the same script, a lane titled "# only" is named in "lanes outside the set, left as written: # only" (card3-fail-before.txt). PASS-AFTER: lane_actors 27 passed, 0 failed (card3-pass-after.txt); heal_board 26 passed and heal_descriptors 2 passed, so the heal-board pair cases still match. skills/lanework/scripts/heal-board.py is untouched. No Markdown under skills/ changed; check-refs 284 references, 0 missing; check-sizes 61 rows, 0 wrong. The info line is added only for lanes in the matched set.
