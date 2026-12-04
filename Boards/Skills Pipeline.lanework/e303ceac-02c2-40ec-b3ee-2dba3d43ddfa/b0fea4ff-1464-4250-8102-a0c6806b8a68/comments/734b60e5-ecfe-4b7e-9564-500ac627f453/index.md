---
schema: 1
kind: comment
created:  {at: 2026-12-04T05:17:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T05:17:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the heal dry run now says where the actor sentence goes from the same test the insert uses, merged to main as `b0a458c8`.**

- **What changed**: `skills/heal/scripts/heal-descriptors.py` (code commit `1782cbcf`) takes the dry-run wording from the predicate that places the sentence, so a body that opens with markup reports "above the body". `skills/heal/references/descriptors.md` and the README sizes follow. Built on one branch with [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676).
- **Fail-before**: at merge-base `550aedc4`, `tests/smoke.sh --only lane_actors` ran 15 ok then failed on the new case: the dry run printed "after its first sentence" where the insert goes above the body. On the branch: 26 passed. The reviewer repeated both runs and approved in round 1 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68/3f714a5e-5a2e-49a9-b5e5-601fe1e7f974)).
- **Gate**: full smoke on `832e05a5`, six groups in parallel, all exit 0: 526 passed, 0 failed (74, 129, 95, 142, 68, 18). Main then moved only by board commits; after the rebase the diff outside `Boards/` against the gated head is empty. `check-sizes`: 61 rows, 0 wrong.
- **Left open**: three review notes (the order sub-case passes before the fix; a plain title with a space before a number sign reads three ways; the README date list) go to their own cards.
