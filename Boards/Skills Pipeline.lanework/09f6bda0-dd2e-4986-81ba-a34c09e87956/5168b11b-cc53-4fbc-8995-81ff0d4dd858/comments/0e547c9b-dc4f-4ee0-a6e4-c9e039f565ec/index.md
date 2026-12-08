---
schema: 1
kind: comment
created:  {at: 2026-12-08T09:12:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T09:12:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Timing run: `braces` took 11 min 32 s, but not on a quiet enough machine to judge the 10-minute line.**

`--only static,braces` on `main` at `d031d47e`: 30 passed, 718 s in all. Load 9.6 at the start, 22.9 at the end, 10 cores. The line is 10 minutes with load below the core count, so this run neither passes nor fails it. One case, the many-script stamp case, took 7 min 25 s of the section.

Still open: one run with the load under 10 throughout.
