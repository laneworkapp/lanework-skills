---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:18:57Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T04:18:57Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Both red runs fail as predicted and the green `static,braces` run passes, 28 ok lines, the guard never tripped; `braces` took 8 min 49 s at load 22 to 29 on 10 cores.**

- **Evidence, red, constant snapshot**: `bsnap` returning a constant, ok 9 to 15 pass, then `bsnap misses a changed byte`, failed in section braces. [Run](attachments/ce92ba84-bd25-4761-ba8f-3134864b8d9e/blob.txt).
- **Evidence, red, no guard**: the two `svsame` calls removed, ok 9 to 15 pass, then `svcheck passes a same-second refusal`. [Run](attachments/61842151-f298-4fc9-931a-b9d62db5938a/blob.txt).
- **Evidence, green**: commit `3a2ebc17`, clean tree, `--only static,braces`, 28 passed: 8 from `static`, then 20 in `braces`: 7 existing lines, the new case (ok 16) and 12 existing lines. The same 19 `braces` texts as `main`: the diff touches no `ok` line. [Run](attachments/7d576b0d-3bc9-48da-a75d-0489eaf5184e/blob.txt).
- **Seconds per case**, green run beside the timed run at `6f77bde5`:

| case | timed run | now |
|---|---|---|
| stamp values over 11 scripts (was ok 130) | 1025 s | 412 s |
| control characters (was 132) | 948 s | 16 s |
| reserved names (was 133) | 1678 s | 25 s |
| null, true, 123 (was 134) | 195 s | 50 s |
| the four together | 3846 s | 503 s |
| the section | 3873 s | 529 s |

- **Load**: 22.7 at the start of `static`, 29.2 at the end, 10 cores. Not below the core count, so the 10-minute line is not shown by this run; the section finished inside it anyway. The four cases take 13 percent of their timed seconds.
- **Attached**: the three runs, timestamps from the clock at each line, lock waits removed (11, 5 and 10 holder changes before the three runs).
