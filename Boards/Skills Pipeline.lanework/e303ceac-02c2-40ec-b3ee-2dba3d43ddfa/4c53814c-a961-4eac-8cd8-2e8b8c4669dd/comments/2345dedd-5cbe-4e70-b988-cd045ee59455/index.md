---
schema: 1
kind: comment
created:  {at: 2026-12-04T07:49:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T07:49:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: `read-board.sh` breaks `order` ties by folder name, for cards and lanes, merged to main as `14e0eea0`.**

- **What changed**: the sort key in `skills/lanework/scripts/read-board.sh` is `order` then folder name, matching `arm-pass.sh`; built on the branch of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f). Two cases in `arm_pass` in `tests/smoke.sh`.
- **Fail-before**: unchanged script printed tied cards as "bbbbbbbb aaaaaaaa" where `arm-pass.sh` gives "aaaaaaaa bbbbbbbb", and tied lanes `Alder` before `Yonder` against their folder order. On the branch both cases pass. Reviewer approved in round 1 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd/c4041c23-847e-45af-b0e5-2b0cd476d4a4)).
- **Gate**: full smoke on `9ef9a203`, six groups in parallel, all exit 0: 535 passed, 0 failed (74, 129, 96, 150, 68, 18). Main then moved only by board commits; after the rebase the diff outside `Boards/` against the gated head is empty.
- **Left open**: nothing on this card.
