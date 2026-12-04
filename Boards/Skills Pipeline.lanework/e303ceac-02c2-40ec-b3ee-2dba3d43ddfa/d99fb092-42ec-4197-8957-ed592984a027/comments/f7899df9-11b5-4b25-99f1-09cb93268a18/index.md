---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:02:50Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:02:50Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: replace cat -A in the migrate failure line and add a case that exercises it**

- **Scope**: `mg_check()` in `tests/smoke.sh` and one new case in `sec_migrate`
- **Verify**: the new case red with `cat -A`, green with `cat -vet`; `--only migrate`; full smoke before merge
- **Where**: branch `card/migrate-labels`, worktree `.claude/worktrees/migrate-labels`, one pass with the two other migrate cards
