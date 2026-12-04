---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:17:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:17:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: `tests/merge-case.sh` now stops at a merge that fails without a conflict and prints the merge output when the no-driver control misses, merged to main as `a39671ee` (reviewed as `5960d4e2`, the same change before clean rebases).**

- **What changed**: `tests/merge-case.sh` only.
- **Fail-before**: with a stub git that refuses the merge, the earlier script stopped at the control with "no conflict marker without the driver" and no merge output. After, it stops at the merge with "the merge did not stop on a conflict: no CONFLICT in its output". With real git, merge, rebase and nodriver modes each exit 0, and nodriver passed 20 of 20 under a loop of merge and rebase runs ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/832540a4-1833-4f75-b41c-886a8cbbd5ec/f0dc5bb4-7f66-4328-a2a2-1250b81a8df8), APPROVE).
- **Gate**: full smoke on `a7e3d442`, the batch head, six groups in parallel, all exit 0: 77, 129, 102, 158, 68 and 18 passed (552), 0 `not ok`. Main had moved only by board commits since, so the batch was rebased and merged with no difference outside `Boards/`.
- **Left open**: the cause of the one earlier stop is not shown, since no run stopped again; the next miss now prints what the merge said.
