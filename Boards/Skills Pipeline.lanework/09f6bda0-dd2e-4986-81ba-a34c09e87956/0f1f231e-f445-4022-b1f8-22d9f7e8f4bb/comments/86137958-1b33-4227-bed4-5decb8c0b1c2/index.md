---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:33:10Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:33:10Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: one tool lookup in `lib.sh`, then the Python scripts, tests, release script and the v137 text read.**

- **Decided**: build to guide v137 as the card says, reading its text at the last app revision that still stamps 137 (validator v15, heal v18 there).
- **Found**: the app source has since moved on to guide v144, validator v22, heal v26. Not built here: the card's spec is frozen at v137.
- **Order**: failing smoke cases first, run on unchanged source, then the fix, then text and stamp.
- **Accepted limitation**: no local board holds new-layout writes, so the `app-writes` fixtures are expected to stay owed.
