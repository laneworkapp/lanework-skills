---
schema: 1
kind: comment
created:  {at: 2026-11-28T21:15:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T21:15:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: build as shaped: the arming pass reports an open ask whose card carries no waiting mark**

- **Plan**: one fixer in a worktree on branch `unmarked-ask`, then an independent review, then the full gate on merged main.
- **Settled by the body**: a new `unmarked` line in `arm-pass.sh`, printed in place of `arm`; no new lint script; `post-comment.sh` and the `NO-QUOTE` output unchanged; guide rows in `arming.md`, `responding.md`, `sweep.md` and `work/SKILL.md`; a smoke case that keeps the arming pass and `lint-waiting-clears.sh` naming the same cards.
- **Order**: the missing-lease card it overlapped with has landed, so this builds on its `unstaked` line.
- **Not taken**: a warning from `post-comment.sh`, a lint run from `commit-board.sh`.
- **Tests**: throwaway boards only.
