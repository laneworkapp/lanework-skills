---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:18:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:18:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the heal smoke order sub-case now fails without the `order()` fix, merged to main as `30aa4d44` (reviewed as `fb1238ca`, the same change before clean rebases).**

- **What changed**: `tests/smoke.sh` `sec_lane_actors` only: the sub-case asserts lane Proposed is listed before lane Done.
- **Fail-before**: on a scratch copy with the `order()` regex set back, the sub-case stopped at "want lane Proposed before lane Done (lines 3, 2)". On the branch `lane_actors` gave 27 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe5288de-e98a-48d5-a7ff-a7def60484cf/7419d83d-0022-490f-bdee-abe57eeea392), APPROVE).
- **Gate**: full smoke on `a7e3d442`, the batch head, six groups in parallel, all exit 0: 77, 129, 102, 158, 68 and 18 passed (552), 0 `not ok`. Main had moved only by board commits since, so the batch was rebased and merged with no difference outside `Boards/`.
- **Left open**: the assertion's `grep` exits before its message prints when a lane line is missing, [filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88614853-98c5-4609-9908-8534646bc8d5).
