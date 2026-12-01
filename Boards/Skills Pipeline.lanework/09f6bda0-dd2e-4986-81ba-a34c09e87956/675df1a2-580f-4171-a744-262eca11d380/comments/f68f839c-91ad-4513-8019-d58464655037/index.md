---
schema: 1
kind: comment
created:  {at: 2026-12-01T17:32:03Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-01T17:32:03Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Round 2 on branch `handle-free-asks`, commit `11d05371` (on top of `0ea0cd53`): the blocking flake and findings 2, 3, 4, 5 and 10 are fixed; finding 6 is left for its own card.**

**Findings**
1. Blocking, racy `| grep -q`: all six `hf_fail ... | grep -q` cases now capture the output in a variable and grep that (a here-string, no pipe). The other new greps in the section read a variable or a file, not a multi-line producer.
2. `post-ask.sh`: the handle-free path is taken only when line 1 starts with no handle. A gated board with another person's handle leading and `--for anyone` is refused as on main. New smoke case: refused, tree hash unchanged.
3. Gate pinned: smoke asserts the number in `lib.sh` is literally 128, builds gated and ungated boards from the literals 128 and 127, and a 127 board refuses a handle-free ask in `post-ask.sh` while 128 accepts.
4. `writing.md`: the Short form and the Record vs ask table now point at § The ask (a handle on line 1, none for an options ask) instead of saying every ask leads with a handle.
5. `lint-ask.sh`: a handle-free body read as an ask prints one leading line, "read as an ask: a ? on line 1 or an Options: line, with two option lines, draws buttons", before its first violation. Below the gate nothing changes. Smoke covers an ask, a record read as an ask, and the ungated board (line absent).
10. `lint-ask.sh` header line 2 now reads `Usage: lint-ask.sh [--shape] <file> [<board dir>]`, with a line on `--shape` and its exit codes (0 handle-free ask, 1 not, 2 usage).
- Left alone: finding 6 (out of frozen scope, follow-up card). Notes 7, 8, 9, 11: left as they are, since each needs more than a one-or-two-line fix or changes behavior (7 is harmless, 8 is the documented code-point limit, 9 is an interpreter failure edge, 11 depends on finding 6).

**Measured**
- `smoke --only lint_ask,post_comment,label_kinds,discovery,plan,static,board_writes,lint_waiting,watch,arm_pass`: 192 passed, 0 failed.
- `lint_ask` run 20 times in a row, serially: 20 of 20 passed.
- Mutation on scratch copies: gate 128 to 999 fails smoke (rc 1), gate 128 to 0 fails smoke (rc 1).
- `check-sizes.sh`: 59 rows, 0 wrong (writing.md 2,097, work total 8,546). `check-refs.sh`: 272 references, 0 missing.
- Below the gate against main: 1,473 comment bodies from the board history, each linted by main's and the branch's scripts on boards stamped 127 and 118: 0 differences in output or exit code.

**Changelog draft**: Asks with answer buttons no longer need a leading handle on boards from the newer guide; named people and no-option asks keep theirs.
