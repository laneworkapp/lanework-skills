---
schema: 1
created: {at: 2026-12-02T01:41:54Z, by: {name: "Rouslan Z", kind: "human"}}
modified: {at: 2026-12-02T01:41:54Z}
kind: comment
---
1 -- no need to additional ui controls for the ask key

2 -- they key alone meets that rule. the app will render handle from ask.for for visibility. not something a skill needs to worry about.

3 -- the app will handle malformed question. but we also need to make sure a script (lint? validate?) helps the skill to make sure question is validly formatted

4 -- 0.13 waits for this to get sorted out