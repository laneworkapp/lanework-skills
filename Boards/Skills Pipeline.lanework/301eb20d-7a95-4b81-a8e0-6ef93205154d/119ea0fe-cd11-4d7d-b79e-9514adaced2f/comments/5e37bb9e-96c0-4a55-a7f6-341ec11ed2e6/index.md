---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:04:54Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:04:54Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped to the bar.** Checked the item 9 case and `probe()` in `sec_watch` against main: the fixed `sleep 2` is there, and `probe()` hard-codes the `$PB` board, the `$W2` log and the `Probe.lanework` name, so the card's "share the helper" needs two optional arguments first (body now says so).
- Changed: repro with a delaying fswatch shim scoped to `Item9.lanework`, the probe parameters, a mutant check, and the two-write change from c4f7e824 carried in one pass.
- Measured: nothing run; smoke is off limits while the full run is in progress. Read `watch-boards.sh`: the baseline snapshot precedes fswatch, so an early append fires no event, which confirms the race.
- No overlap with other Shaping, Proposed, Approved or Active cards.
