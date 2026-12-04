---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:04:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:04:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: build after 88adebf6 on the same branch, tests first on both sides of each number**

- **Order**: second commit on `card/ask-gates`, after the no-stamp reading from 88adebf6 is in `lib.sh`.
- **Tests**: smoke cases for `post-comment.sh --ask` (129 refuses, 130 and no stamp write), `migrate-asks.py` (129 refuses with the line naming 129, dry run exits 0 with the note, 130 and no stamp convert) and `post-ask.sh` with two `--for` (104 refuses, 105 writes the list, one `--for` at 104 posts). Run each against the unchanged source for FAIL-BEFORE.
- **Fix**: `WAITING_LIST_GUIDE=105` and `waiting_lists_ok` in `lib.sh`; the gates in `post-comment.sh`, `post-ask.sh` and `migrate-asks.py` (which asks `lib.sh` through bash); the refusals documented in the migrate rules and SKILL, and one clause in writing.md.
- **Gate**: scoped sections only, including every section that posts asks or comments.
