---
schema: 1
kind: comment
created:  {at: 2026-12-07T15:52:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T15:52:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**`static,braces` passed 28 of 28 on `main` (`138b35a3`), but the run does not settle the 10-minute line: `braces` took 14 min 10 s with the load above the core count throughout.**

- **Load**: 12.54 at the start, 27.00 at the end, 31.50 seen part way, on 10 cores. Done-when asks for a load below the core count, so this is neither a pass nor a miss.
- **Per case, seconds** (from the section's start, then line to line): ok 9: 8; 10: 1; 11: 1; 12: 2; 13: 3; 14: 2; 15: 1; 16: 1; 17: 656; 18: 14; 19: 28; 20: 51; 21: 67; 22: 0; 23: 2; 24: 0; 25: 0; 26: 11; 27: 2; 28: 0.
- **Beside the earlier run**: 8 min 49 s at load 22 to 29, so load alone does not explain the difference. Not looked into.
- **Guard**: no call ended in the same-second refusal.
- **Run**: [output](attachments/9d80c81f-c742-4468-ba96-aee73ec313d9/blob.txt), with a clock time on each line; the scratch path line and warnings left out.
- **Left**: one run with the load below 10.
