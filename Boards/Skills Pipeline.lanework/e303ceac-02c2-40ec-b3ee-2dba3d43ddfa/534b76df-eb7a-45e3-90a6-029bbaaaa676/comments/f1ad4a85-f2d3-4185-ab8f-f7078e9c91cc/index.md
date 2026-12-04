---
schema: 1
kind: comment
created:  {at: 2026-12-04T05:17:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T05:17:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: heal reads a lane title or order that carries a trailing YAML comment, and names lanes outside the set, merged to main as `b0a458c8`.**

- **What changed**: `skills/heal/scripts/heal-descriptors.py` (code commit `1782cbcf`) strips a trailing comment from a lane title or order line (quoted and plain forms, a number sign inside quotes or with no blank before it kept), and the report lists each lane it leaves alone because its title is outside the set. Built on one branch with [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68).
- **Fail-before**: at merge-base `550aedc4`, a dry run on a founded board whose Proposed title has a trailing comment and an empty body printed `0 changes in 0 files`; on the branch it prints `lane Proposed: fill-body`, 1 change. The reviewer replayed the quoted, plain and outside-the-set sub-cases by hand at the merge-base (all three fail there, pass on the branch) and approved in round 1 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676/cb96f49f-77e3-4ac1-a0e4-956422cd299b)).
- **Gate**: full smoke on `832e05a5`, six groups in parallel, all exit 0: 526 passed, 0 failed (74, 129, 95, 142, 68, 18). Main then moved only by board commits; after the rebase the diff outside `Boards/` against the gated head is empty.
- **Left open**: the `order` sub-case passes at the merge-base too, so the order half has no fail-before of its own (an unreadable order only moved the lane to the end of the report); that and two further review notes go to their own cards.
