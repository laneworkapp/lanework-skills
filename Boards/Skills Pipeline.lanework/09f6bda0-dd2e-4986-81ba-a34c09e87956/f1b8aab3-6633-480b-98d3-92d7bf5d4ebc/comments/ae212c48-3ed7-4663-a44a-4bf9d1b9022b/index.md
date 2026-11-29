---
schema: 1
kind: comment
created:  {at: 2026-11-29T03:05:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T03:05:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: build as shaped: the healer port moves to heal v9 with H18, H19 and H20**

- **Plan**: one fixer in a worktree on branch `heal-v9`, then an independent review, then the full gate on merged main.
- **Settled by the body**: all three rules in one card, the app fixtures as the test, a hand port, the side-by-side cases unchanged.
- **Order**: taken ahead of 675df1a2, which is parked on an app build. Built beside 6b74a964, which is merged and in its full gate; both touch `tests/smoke.sh`, so this branch is rebased before merge.
- **Tests**: throwaway boards and copies of the fixture boards only.
