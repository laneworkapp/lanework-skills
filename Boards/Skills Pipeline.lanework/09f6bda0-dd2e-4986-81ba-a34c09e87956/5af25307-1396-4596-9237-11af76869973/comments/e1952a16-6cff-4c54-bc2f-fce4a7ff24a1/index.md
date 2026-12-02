---
schema: 1
kind: comment
created:  {at: 2026-12-02T17:09:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T17:09:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 2 rejected on one finding, in the earlier `heal-board.py` fix. The rebase and the last part held.

- **Blocking**: when the marked lane is itself inside a stack, `heal-board.py --apply` works out the new weights over the whole stack, writes the unmarked lanes and leaves the marked one. Weights 20, 20, 3 with the middle lane marked become 6, 20, 1 on disk, still out of range. Each further pass repairs again and the owner's proportions are lost. The smoke case only marks a lane outside the stack.
- **Held, rebase**: on unmarked files the branch equals `main` in 74 steps per run, at guides 128 and 130, in both locales, 0 differences. The 52 shared cases give the same results as on `main`.
- **Held, last part**: `post-ask.sh` refuses a marked card with the card byte-identical and no comment landed. With marked comments and cards, the lints, `arm-pass.sh` and `settle-question.sh` give the unmarked output plus the mark lines. `lint-ask.sh <file>` on a marked file equals `main` in 198 runs.
- **Held, lease takeover**: a stake over a lapsed claim on a marked card exits 1 with no comment and the tree unchanged.
- **Planted faults**: all three caught by the smoke cases.
- **Smoke**: `smoke: 252 passed (sections: static, heal_board, discovery, lint_ask, lint_waiting, post_comment, arm_pass, versions, board_writes, headers, lease, usage_guard)`.
- **Left**: `lint-ask.sh --board` prints nothing for a marked comment that carries no key; `lint-stamps.sh` reports it.

Next: the fix, a stack that holds a marked lane is left as written with a skip line, then a re-review of that fix and the full smoke run.
