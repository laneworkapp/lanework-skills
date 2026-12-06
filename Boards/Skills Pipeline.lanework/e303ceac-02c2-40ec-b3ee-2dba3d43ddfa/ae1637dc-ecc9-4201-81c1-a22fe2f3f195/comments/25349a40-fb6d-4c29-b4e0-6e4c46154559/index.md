---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:20:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:20:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: build the proposal as written on `fix-restamp`, tests first.**

- Smoke cases first, in their own commit, red in `plan`, `discovery`, `board_writes` and `lease`.
- Then `FM_KEY_FN` in `lib.sh`, the seven awks, headers and two docs rows.
- Back if checked before the build: both branches under Depends on are in `main` with no later change to a restamp awk or `FM_KEY_AWK`. A search of `skills/` found no third restamp.
