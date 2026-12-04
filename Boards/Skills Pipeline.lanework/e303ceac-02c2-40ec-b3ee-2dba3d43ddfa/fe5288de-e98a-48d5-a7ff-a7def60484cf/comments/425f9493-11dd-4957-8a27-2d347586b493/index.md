---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:01:37Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T12:01:37Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence (fixer), commit fb1238ca on card/batch-2. Measured. FAIL-BEFORE: a scratch copy of the tree (never committed) with the order() regex in heal-descriptors.py set back to order:\s*(-?[0-9.]+)\s*$, --only lane_actors: 16 cases pass, then the order sub-case stops on the new assertion "want lane Proposed before lane Done (lines 3, 2)" with lane Done listed first, the fill-body assertion before it passing (card4-fail-before.txt). PASS-AFTER on the branch: lane_actors 27 passed, 0 failed (card4-pass-after.txt). The quoted and plain sub-cases are unchanged; tests/smoke.sh only.
