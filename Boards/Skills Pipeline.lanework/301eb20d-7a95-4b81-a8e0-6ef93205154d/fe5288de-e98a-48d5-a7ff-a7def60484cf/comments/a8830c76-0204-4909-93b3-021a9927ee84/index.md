---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:07:12Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:07:12Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Shaped to the bar; recommendation Build.
Checked: the claim holds. On a throwaway board with Proposed (order 3072 # x) and Done both emptied, heal-descriptors.py from before commit 1782cbcf lists lane Done before lane Proposed, main lists Proposed first, and both print fill-body for Proposed, so the sub-case's assertion cannot fail.
Changed: the body gives the exact sub-case change (empty Done, compare line numbers), names sec_lane_actors, and a fail-before route that does not need the full smoke run: tests/smoke.sh --only lane_actors with the pre-fix script or order() regex.
Overlap: none.
