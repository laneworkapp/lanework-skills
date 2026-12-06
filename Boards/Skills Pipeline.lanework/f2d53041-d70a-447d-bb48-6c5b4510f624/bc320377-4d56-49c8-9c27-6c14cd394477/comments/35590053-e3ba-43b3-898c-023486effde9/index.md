---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:46:40Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:46:40Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Proposal written: build the three one-line fixes after the restamp keys fix merges.**

- **Decided**: as the counsel record; the body now carries it.
- **Evidence**: the three faults read in `main`. A stand-in writer piped into an early-exit `awk` under `pipefail` ended with status 141; the read-to-end form exited 0. A pattern search of `sec_arm_pass` found the one such pipe. The five fixes in build, compared as files, leave these three places alone so far.
- **Accepted limitation**: the restamp keys fix had not yet changed `lib.sh` or the helper doc, so the awk-fragment entry is written against whatever it lands. No smoke run.
