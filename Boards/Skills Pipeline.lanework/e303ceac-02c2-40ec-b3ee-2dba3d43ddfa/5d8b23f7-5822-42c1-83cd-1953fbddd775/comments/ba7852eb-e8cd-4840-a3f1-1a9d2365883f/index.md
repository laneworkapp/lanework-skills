---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:19:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T17:19:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: the merge pass stops failing a board on retired keys that neither side wrote, and still fails on one the merge itself brings in**

- **Scope**: the validate step of `resolve` in `lanework-merge.py`, `merge/references/rules.md`, a `retired` mode in `tests/merge-case.sh`, one line in `tests/smoke.sh` `sec_merge`
- **Verify**: the body's `retired` cases red before, green after, with the positive control; the existing merge-case modes; full smoke before merge
- **Where**: branch `card/merge-retired`, worktree `.claude/worktrees/merge-retired`
