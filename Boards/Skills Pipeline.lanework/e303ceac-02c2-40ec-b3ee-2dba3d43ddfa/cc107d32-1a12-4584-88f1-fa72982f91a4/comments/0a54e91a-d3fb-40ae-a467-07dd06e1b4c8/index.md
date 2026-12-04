---
schema: 1
kind: comment
created:  {at: 2026-12-04T07:49:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T07:49:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: `read-board.sh` prints a folded title whole and the right id for a title with a tab, merged to main as `14e0eea0`.**

- **What changed**: titles in `skills/lanework/scripts/read-board.sh` are read as parsed values and flattened to one line; built on the branch of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f). Two cases in `arm_pass` in `tests/smoke.sh`.
- **Fail-before**: unchanged script printed "long text, folded over  [dddddddd]" (second line lost) and "tab  [inside^Ic]" (id taken from the title). On the branch: "long text, folded over a second line  [dddddddd]" and "tab inside  [cccccccc]". Reviewer approved in round 1 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4/8d7e6cbe-d783-4f02-a00d-b762569501b7)).
- **Gate**: full smoke on `9ef9a203`, six groups in parallel, all exit 0: 535 passed, 0 failed (74, 129, 96, 150, 68, 18). Main then moved only by board commits; after the rebase the diff outside `Boards/` against the gated head is empty.
- **Left open**: a block-scalar title still prints with its indicator; filed as its own card.
