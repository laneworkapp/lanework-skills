---
schema: 1
kind: comment
created:  {at: 2026-12-04T06:07:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T06:07:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: when both sides of a board merge change a comment's `ask`, the earlier side's key is now quoted in the merge comment, merged to main as `2e404b29`.**

- **What changed**: `skills/merge/scripts/lanework-merge.py` (code commit `b452d4f2`) keeps the later `ask` as before and writes the losing one into the merge comment; `skills/merge/references/rules.md` gains the row; `tests/merge-case.sh` gains the case; README sizes follow.
- **Fail-before**: with the new case in place and the merge script unchanged, `tests/merge-case.sh` in its merge, rebase and no-driver modes all exit 1 with "ask: the earlier key is not in the merge comment", while the later-key-kept check passed. On the branch the three modes exit 0. The reviewer rebuilt the both-changed sub-cases in all three modes and approved in round 1 ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f/37c18d80-7fa6-4d86-b950-5aaa872a6b96)).
- **Gate**: full smoke on `d91eacf6`, six groups in parallel, all exit 0: 526 passed, 0 failed (74, 129, 95, 142, 68, 18). Main then moved only by board commits; after the rebase the diff outside `Boards/` against the gated head is empty.
- **Left open**: review notes on the merge comment wording and equal stamps, and on the committed board validator having no ask rules, go to their own cards.
