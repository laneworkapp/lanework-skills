---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:35:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:35:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped: poll for the wait line, settle about 1 s, then run the negative checks; no open call.**

- **Checked**: the case, `waitfor` and `take_lock` on main at `6eca1498`.
- **Corrected**: `waitfor` sits inside `sec_lease`, so `sec_commit_board` cannot see it in any run, not only under `--only`. The body moves it to the prelude.
- **Measured**, with the case's lines on a throwaway repo: a 3 s late start reproduces the false failure; mutant A fails at the poll after 21 s; mutant B passes a bare poll 3 of 3 and fails with a 1 s settle 3 of 3.
- **Added**: how to build mutant B, since leaving the lock loop alone stops at the ownership check.
