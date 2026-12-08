---
schema: 1
kind: comment
created:  {at: 2026-12-08T16:47:01Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T16:47:01Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built and committed as `b58a3c8c`: the skills find the board tools in `.bin/` first, and the old layout still works.**

Changed, code: one lookup in `lib.sh` for the three card scripts, the same order in `heal-board.py`, the merge validator and `release.sh`; merge versions `.bin/` and `.agentguide/` as app files; scope map and scenario setup follow.

Changed, text: `lanework` (authority, writes, founding, healing, format, reading, finding, board-kinds, label-kinds), `work` (writing, sweep, fixer, shaper, two prompt templates), `watch` (arming, events), `merge` rules, `heal`, `discovery` records, docs, README counts, changelog, stamp v137.

No change needed: `plan`, `migrate`, `import`; the watcher already sees `.agentguide/` edits.

Decided: multi-part asks get one sentence on how an answer reads; `post-ask.sh` still writes none.

Evidence, before (new tests, old source): heal_board, board_writes, release_gate and merge each failed as the card describes. A `.bin/` board went unvalidated and accepted a rejected card; a `.bin/` conflict left `.theirs` files and failed validation.

Evidence, after, old layout: 410 passed, 21 sections. Worktree board copy rearranged to the new layout, then restored: 220 passed, 14 sections. check-refs 340/0, check-sizes 70/0.

Accepted limitation: the full suite was not run; `scope.sh` names full. Merging an old-layout branch into a new one can bring back a `.schema/bin` file; `.bin/` still decides.

Found: `tests/fixtures/app-writes/` re-copy is owed, since this board is still guide v131 in the old layout. The app has since moved to guide v144, heal v26, validator v22, outside this card. The healer port stays on lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af8b67fd-2009-43c5-a6e7-bd29356889fa.
