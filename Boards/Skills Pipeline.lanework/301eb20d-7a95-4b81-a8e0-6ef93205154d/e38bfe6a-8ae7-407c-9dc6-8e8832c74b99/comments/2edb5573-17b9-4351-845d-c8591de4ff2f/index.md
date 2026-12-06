---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:25:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-06T15:25:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**Note from card 19c5ea7e (lint-stamps inner keys).** That card reads the inner keys `at` and `since` of the three stamps in any spelling, in `lint-stamps.sh` only. Seven other scripts read an inner `at` of a comment's `created` only in its plain spelling and are left to this card: `lease.sh`, `post-comment.sh`, `post-ask.sh`, `lint-waiting-clears.sh`, `lint-leases.sh`, `arm-pass.sh` and `settle-question.sh`. Grepped, not run.
