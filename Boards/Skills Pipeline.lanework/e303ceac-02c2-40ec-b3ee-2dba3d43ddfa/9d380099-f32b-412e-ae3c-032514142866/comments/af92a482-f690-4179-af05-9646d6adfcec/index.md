---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:15:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T16:15:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: one guide gate in lib.sh, where no guide file reads as current and a guide with no readable number reads as older; the post-ask refusal wording folded in**

- **Scope**: `lib.sh` `guide_absent` and `guide_gate` with their three callers, `post-comment.sh`, `post-ask.sh`, `settle-question.sh`, `writing.md` Older boards, the migrate wording, gate cases in `tests/smoke.sh`
- **Verify**: the body's gate cases red on main, green after; the touched sections; full smoke before merge
- **Where**: branch `card/guide-gate`, worktree `.claude/worktrees/guide-gate`
