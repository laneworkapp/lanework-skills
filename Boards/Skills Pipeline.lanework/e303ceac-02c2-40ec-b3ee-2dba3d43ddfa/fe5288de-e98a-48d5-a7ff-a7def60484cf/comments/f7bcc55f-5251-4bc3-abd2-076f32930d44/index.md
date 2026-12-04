---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:55:36Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:55:36Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (fixer, commit 4 of 4): in the order sub-case of the heal loop in sec_lane_actors only, also empty the Done lane body and assert the lane Proposed line comes before the lane Done line, by grep -n line numbers. Fail-before shown against a scratch copy of heal-descriptors.py with the order() regex reverted to the pre-1782cbcf form (the committed file is never reverted); green on the branch. tests/smoke.sh only. Written after card 3 so the two blocks in sec_lane_actors stay separate and contiguous.
