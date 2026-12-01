---
schema: 1
kind: comment
created:  {at: 2026-12-01T18:55:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T18:55:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: merged to `main` at `78a942df` after two review rounds, and the full smoke is green on the merged tree.**

- **What shipped**: on a board whose guide reads v128 or later, an ask with options needs no leading handle. An ask for a named person keeps that handle on line 1, and an ask with no options keeps the anyone handle. Below v128 everything behaves as before.
- **Files**: `work/scripts/lint-ask.sh` (with a new `--shape` mode), `work/scripts/post-ask.sh`, `work/templates/ask.md`, `work/references/writing.md`, `lanework/scripts/lib.sh` (`handle_free_enabled`), `tests/smoke.sh`, `README.md` sizes.
- **Gate checked against the guide**: the app repo `main` carries guide v128, which says to leave the handle off only on a board whose guide line reads v128 or later.
- **Evidence**: reviewer round 2 approved `11d05371` (rebased to `78a942df`). Full smoke on merged `main`: 32 sections in 6 groups, all rc 0 (62, 115, 85, 132, 67, 17 passed). `check-sizes.sh` 59 rows, 0 wrong. `check-refs.sh` 272 references, 0 missing.
- **Different from the card**: round 1 was rejected for a flaky new smoke case, fixed in round 2. The repo guide stamp stays at v127, because no released app build writes v128 yet and the fixtures cannot be re-copied until one does.
- **Left open**: the checks for an ask with no waiting mark do not see a handle-free ask, filed as [Checks for an ask with no waiting mark miss asks that have no leading handle](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/27b2d55a-1c52-4b14-9a34-2cddee305971). Three reviewer notes on wording and five edge-case notes are left as they are, listed in the round 2 verdict.
- **Changelog**: Asks with answer buttons no longer need a leading handle on boards with the newer guide; asks for a named person keep theirs.
