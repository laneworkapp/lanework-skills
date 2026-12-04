---
schema: 1
kind: comment
created:  {at: 2026-12-04T02:08:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T02:08:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built on `card/ask-gates` as ee25ad6e: a board with no guide stamp reads as current for `key_only_asks` and `ask_handle`.**

- **Decided**: `cite_enabled` and `relations_enabled` keep their no-stamp reading (not about questions); their comment now says so. A comment in `lib.sh` and writing.md § The ask, Older boards, say no stamp reads as current.
- **FAIL-BEFORE** (merge-base 550aedc4, `--only lint_ask`): the changed gate case stops with `key_only_asks: at 130 true, below it false, with no guide (read as current) true`; the new cases sit after it, so the card's repro was also run on the old `lib.sh`: `post-ask.sh --for anyone` with two options on a `found-board.sh` board exits 0 and writes `@anyone Should we keep the lane?` plus `Options:` lines, no `ask`. Raw: build/ask-gates/c1-before.txt, c1-failbefore-repro.txt in the scratchpad.
- **PASS-AFTER**: `--only lint_ask` 17 passed, including both new cases (post-ask on a no-guide board writes `ask:` with `for: anyone`, both options, Recap last, prose body, `ask-key.py check` passes; file-question on a no-guide discovery board: `waiting.for` and `ask.for` are `anyone`).
- **Fallout fixed in tests** (cases that used a no-stamp board as the old-form board now stamp it below the gate): lint-ask `--board` and the below-gate loop, the `lint_waiting` Clears board and byte-order-mark board, the `arm_pass` Unmarked board. The `none` iterations of their gate loops now expect the at-gate result.
- **Population**, at head bf3993d4 (both cards), each `--only` run on its own: lint_ask 17, post_comment 13, migrate 11, lint_waiting 22, arm_pass 34, discovery 46, plan 19, start_card 18, board_writes 24, lint_stamps 12, lint_leases 13, merge 19, cite_as 10, watch 9, commit_board 35, static 6, headers 3, versions 5, founding 13, lease 64, all passed, 0 failed. `braces` (heavy fuzz loop, machine load average over 200) was still running when this was written. `check-refs.sh` 283 references, 0 missing; `check-sizes.sh` 61 rows, 0 wrong. Full `smoke.sh` not run, the lead's slot.
- **Measured, not reasoned**: every count above is from the section's own `smoke: N passed` line. `post_comment` failed once on a timing case (`same second (real)`) under that load and passed on rerun, 13 passed, with no change between.
