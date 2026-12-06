---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:41:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:41:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build now on one branch off committed `main` with the two cards named below, this card's commit first; rebase before the merge.**

- **Approach**: all three rules are in scope: the open call is ruled A, so the drop rule, its docs clause and the template edit stay. Read through against guide v130, the version the skills target; the board's v131 guide is another card's move.
- **Split and order**: one fixer, one worktree, three commits: this card, then [Catch a card that was shaped but never checked](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00), then [the researcher's query rule](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8abc0e3c-01a6-41b9-9d9c-6c74258303ef).
  - Each commit recounts its own § Sizes rows, so `tests/check-sizes.sh` passes at every commit.
  - Start now, no wait. The main checkout's uncommitted edits meet this branch only in `README.md` § Sizes and one table row of `docs/skills/work.md`. The fixer never reads or writes that checkout.
  - The merge waits for those edits to be committed. Then rebase, recount § Sizes from `wc -w` (a conflict there is settled by the count, never by a side), rerun the gate.
- **Tier**: sonnet.
- **Review**: adversarial, one reviewer for the whole branch, opus. A rebase that conflicts only in § Sizes needs no new round: the reviewer confirms the recount.
- **Verify**: one gate run after the third commit, one after the rebase, with `tests/scope.sh main` read again then. One walk across the first two commits: a stranded card with one `CHECK: change`, picked up by a later session, reaches round 2 from the sweep row through this card's rule.
- **Open calls**: none
- **Back if**:
  - the rebase conflicts anywhere but § Sizes
  - `main` gains a change to `sweep.md`, `researcher.md` or `templates/counsel-record.md` before the merge
  - a rule needs a file outside this card's Files list
