---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:56:18Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:56:18Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: the copy goes right after the readable check in each of the three scripts, and every later read uses a new variable on the copy, so the caller's path stays for messages.**

- **Copy**: `$STAGE/body.in`, with `cat`, its own stderr dropped.
- **Cases**: one block beside an existing case in each section, plus a second small block in `board_writes` beside the `move-card.sh --comment` case.
- **`file-question.sh` message**: its readable refusal names no path, so the copy-failure line is that message followed by the path, as the body asks. The existing readable-check line is unchanged.
- **Red run**: from an export of the test-only commit, so the source can be edited while the run lock is held elsewhere.
