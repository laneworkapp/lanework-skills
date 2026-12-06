---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:56:19Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:56:19Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: add `watch-boards.sh --check` as the body has it, four red smoke cases first.**

- **Tests**: the four `--check` rows go right after the no-`fswatch` case in `sec_merge`, collected so one run on unchanged source shows every red row; the usage pattern in `sec_watch` changes in the same test-only commit.
- **Fix**: the flag is parsed first, ahead of `--skills`; `exit 0` sits on the line after the `fswatch` check, before the first snapshot and `skills_check`.
- **Words**: `arming.md` gets § Check and the shorter bullet; both docs pages and `README.md` § Sizes follow. The § Monitor command line stays byte for byte.
