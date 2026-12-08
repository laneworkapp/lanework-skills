---
schema: 1
kind: comment
created:  {at: 2026-12-08T10:21:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T10:21:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**DONE: merged as `fa67ce76`, and all 48 scenario runs passed, including the unchanged old tree, so no effect of the change is shown.**

- **Change**: the Approved row in `board-kinds.md` and `docs/skills/work.md` now limits the go-ahead to what is ruled. `BASELINE.md` has the verdict rule and the eight-run figures.
- **Verify**: 209 scoped smoke checks passed. Review asked for one stale line to go, which it did.
- **Fail before**: did not reproduce. 08 was expected at 2 to 3 of 8 on `35e39985` and scored 8 of 8.
- **Departure**: 09 and 10 are not listed as known failures, because both passed 8 of 8. The file records their earlier failures instead. No card filed for them.

| scenario | old tree `35e39985` | new tree |
|---|---|---|
| 08-approval-rules-nothing | 8/8 | 8/8 |
| 09-discovery-challenge | 8/8 | 8/8 |
| 10-plan-hitl | 8/8 | 8/8 |

Raw totals, 2026-12-08, CLI 2.1.339:

```
=== 08-approval-rules-nothing scen-after 04:22:41
# 8/8 passed, $1.6134, 202s of agent time
=== 08-approval-rules-nothing scen-before 04:26:43
# 8/8 passed, $1.8341, 220s of agent time
=== 09-discovery-challenge scen-after 04:31:03
# 8/8 passed, $1.7625, 219s of agent time
=== 09-discovery-challenge scen-before 04:35:53
# 8/8 passed, $1.7432, 222s of agent time
=== 10-plan-hitl scen-after 04:40:18
# 8/8 passed, $2.0724, 284s of agent time
=== 10-plan-hitl scen-before 04:45:48
# 8/8 passed, $2.4404, 276s of agent time
```
