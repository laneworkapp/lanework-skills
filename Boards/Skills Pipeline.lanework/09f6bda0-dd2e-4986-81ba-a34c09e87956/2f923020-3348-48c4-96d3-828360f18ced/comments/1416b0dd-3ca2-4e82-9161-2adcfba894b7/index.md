---
schema: 1
kind: comment
created:  {at: 2026-12-08T03:19:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T03:19:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**GitHub's full run of `main` at `ca4e5727` failed** (run 47963539177): 368 checks passed, then `start_card` case 17 reported `post-comment.sh never ran`, with empty output.

Likely cause, not proven: the test waits about 20 s for the script to reach that step, and on that runner the slower reader overran it. Next: longer waits in those cases (test only), then the speed fix.
