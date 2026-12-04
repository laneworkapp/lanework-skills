---
schema: 1
kind: comment
created:  {at: 2026-12-04T02:08:58Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T02:08:58Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built on `card/ask-gates` as bf3993d4, after 88adebf6: both gates are refusals read from `lib.sh`.**

- **Decided**: `lib.sh` gains `WAITING_LIST_GUIDE=105` and `waiting_lists_ok <board>`, no stamp reads as current. `post-comment.sh --ask` checks `key_only_asks` right after the argument and file checks; `post-ask.sh` checks `waiting_lists_ok` only with two or more `--for`. `migrate-asks.py` asks `lib.sh` through `bash -c` (`below_gate`), so no number is copied into Python; a `lib.sh` it cannot read counts as below the gate (fail closed). Messages build the numbers at run time, no guide version string in `skills/`.
- **FAIL-BEFORE** (merge-base 550aedc4): `--only migrate`: `migrate on a v129 board: want exit 1, nothing written, one stderr line naming 129 (rc 0)`. `--only post_comment`: `post-comment --ask on a v129 board: want exit 1, one line naming 129 and the gate, nothing written (rc 0)`. List gate (the case sits after the ask case, so run by hand on the old scripts): v104 board, `post-ask.sh --for kim --for bob` exit 0, `waiting: {for: [kim, bob], ...}`. Raw: build/ask-gates/c2-before-*.txt and c2-failbefore-list.txt.
- **PASS-AFTER**: `--only post_comment` 13 passed (`--ask`: v129 refused, one line naming 129 and the gate, board byte for byte; v130 and no stamp write the key. Two `--for`: v100 and v104 refused with "one handle, or anyone", board unchanged, one `--for kim` still posts; v105, v110, v129, v130 and no stamp write the list). `--only migrate` 11 passed (v129: exit 1, digest unchanged, one stderr line naming 129; `--dry-run` exit 0 with `would convert`, digest unchanged, the note; v130 converts; the existing no-stamp cases still convert).
- **Docs**: migrate `references/rules.md` § Refusals and `SKILL.md` flow steps 1 and 4 (remedy: open the board once in the current app), `work/references/writing.md` § The ask, one clause on each refusal. README Sizes recounted; `check-sizes.sh` 61 rows, 0 wrong; `check-refs.sh` 0 missing.
- **Gate population, scoped sections at head bf3993d4**: the same 20 sections as on 88adebf6, all passed (post_comment 13, migrate 11, lint_ask 17, lease 64, start_card 18, discovery 46, plan 19 and the rest as listed there); `braces` still running under load. No other existing case needed a change for this card.
- **Not covered**: the repro on a scratch board was run as the smoke cases, not separately.
