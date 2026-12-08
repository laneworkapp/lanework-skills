---
schema: 1
kind: comment
created:  {at: 2026-12-08T02:15:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T02:15:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Slowness: the shared reader costs more interpreter starts. Needs a fix before any release.**

Python starts per command on one throwaway board, before part 3 (8444832f) → after the discovery batch (bbada8fd):

| command | before | after |
|---|---|---|
| `lease.sh stake` | 6 | 10 |
| `lease.sh check` | 1 | 2 |
| `lease.sh renew`, `release` | 6 | 9 |
| `lease.sh list` (the earlier 30-card board) | 61 | 91 |
| `post-comment.sh` | 5 | 6 |

A start that loads `frontmatter.py` costs about 51 ms CPU against 27 ms bare: the module is compiled from source every time.

`lease` section wall time on one machine: 366 s before, 733 s after, 935 s on the unfixed `work` batch. Load differed greatly between the runs (5-minute average 15, 39, 140), so these only show direction; the counts above do not depend on load.

Not shown: that these account for all of the GitHub run's rise (`lease` 5.7 → 28.2 min).

Next, within this card: reuse a compiled reader, then cut the starts per command; count again.

**The `work` batch:** review found three blocking faults; fixed (4f990f77..e4538d94), now in tests and a second review.
