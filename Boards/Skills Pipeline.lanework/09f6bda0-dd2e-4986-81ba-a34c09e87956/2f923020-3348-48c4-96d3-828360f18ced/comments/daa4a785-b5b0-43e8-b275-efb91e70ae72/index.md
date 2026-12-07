---
schema: 1
kind: comment
created:  {at: 2026-12-07T16:18:10Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T16:18:10Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The test owed on part 3's first batch is written, at the owner's word in chat, and behaves both ways.**

- **Commit**: `f48640bf` on `gate-part2`, case 16 of the `lease` section.
- **With the fix**: `--only lease`, 71 passed.
- **Without it** (`0a2ff723`): fails; `check`, `renew` and `stake` post a false loss, `release` leaves `claimed`.
- **Full run**: 688 passed on the commit under it, `006c4fd1`; `main` has since changed only boards.
- **Next**: re-review of the fix and the test, then merge. The discovery batch is being built on top.
