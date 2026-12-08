---
schema: 1
kind: comment
created:  {at: 2026-12-07T22:02:43Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T22:02:43Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**GitHub's full run on `bbada8fd` passed, 691 checks, but took 115 minutes against 44 on the last green run.**

- **Slowest rises** (before → after): `braces` 10 → 36 min, `lease` 6 → 28, `start_card` 4 → 15; other large sections about 1.3–1.7×.
- **Scripts alone**: one throwaway board, old (`8444832f`) against new, three rounds on this machine: `lease.sh` stake, renew, release and check and `post-comment.sh` average roughly 1.1–1.6× slower.
- **Not explained**: that does not account for the 3–5× in those three sections. Not established: a slow runner, or lease timers costing more under test.
- **Next**: compare with the next full run before landing the `work` batch; if it repeats, time the `lease` section old against new.
