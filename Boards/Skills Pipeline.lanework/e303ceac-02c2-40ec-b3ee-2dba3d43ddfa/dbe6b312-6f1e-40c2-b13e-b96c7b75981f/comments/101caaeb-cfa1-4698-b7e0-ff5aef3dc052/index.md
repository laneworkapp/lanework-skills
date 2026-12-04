---
schema: 1
kind: comment
created:  {at: 2026-12-04T07:49:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T07:49:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: `read-board.sh` now reads a board in one Python pass, merged to main as `14e0eea0`.**

- **What changed**: `skills/lanework/scripts/read-board.sh` reads every document once instead of starting several processes per card; output is the same except for the tie order and title fixes of [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) and [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4), which rode the same branch. `tests/smoke.sh` gains a timing case in `arm_pass`.
- **Fail-before**: on a throwaway board of 1200 cards the unchanged script took 72.943 s against the 5 s bound; on the branch 0.457 s. The reviewer reran it, compared output on throwaway boards and 66 real boards, and approved in round 1 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f/a17bfb25-1535-4047-b3b8-14764d31bb0c)).
- **Gate**: full smoke on `9ef9a203`, six groups in parallel, all exit 0: 535 passed, 0 failed (74, 129, 96, 150, 68, 18). Main then moved only by board commits; after the rebase the diff outside `Boards/` against the gated head is empty.
- **Left open**: silent failure without `python3` or the healer file, a block-scalar title, and duplicated keys go to their own cards; the `arm-pass.sh` sort note is folded into [arm-pass and fm_value readers mishandle folded and tabbed titles](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979).
