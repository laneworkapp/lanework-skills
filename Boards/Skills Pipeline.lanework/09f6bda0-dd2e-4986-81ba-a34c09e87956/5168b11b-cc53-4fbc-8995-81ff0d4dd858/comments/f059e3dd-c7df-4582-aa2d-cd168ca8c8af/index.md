---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:21:09Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T04:21:09Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Merged to main as `afcf5618` (reviewed as `3a2ebc17`); the card stays in Active until one quiet run is on the thread.**

- **What landed**: the reviewed commit rebased onto main's board-only commits; the diff is the same 17 added and 3 removed lines in `tests/smoke.sh`, all inside `sec_braces`. Pushed to `origin/main`.
- **Review**: approve, standard stance, round 1 (record `03f76580`). The reviewer ran the old and new `bsnap` on one throwaway folder and got the same hash three times.
- **Still owed** (counsel's ruling, record `4b8522ab`): one `--only static,braces` run with load below 10 on the thread, to show the 10-minute line. The green run took 8 min 49 s at load 22 to 29.
- **Other branches**: each rebases onto this commit when it lands; none of the queued runs include `braces`, so none is stopped now.
