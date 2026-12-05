---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:37:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T22:37:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: the board's validator, healer, catalog, ignore file and both guides committed as the app wrote them, and a probe in the merge test that fails on a validator with no `ask` rules**

- **Scope**: one board commit of six app-written files, no hand edit, after a check that neither guide carries a home path; the probe in `tests/merge-case.sh` after the first `validate_board` call, `merge` mode only
- **Verify**: the probe red on a scratch copy holding the earlier validator, green on the committed one; `--only merge` and `--only versions` on the committed state; full smoke before merge
- **Where**: the board commit on main; the probe on branch `card/ask-probe`, worktree `.claude/worktrees/ask-probe`
