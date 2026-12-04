---
schema: 1
kind: comment
created:  {at: 2026-12-04T08:19:47Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T08:19:47Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**After the rebase onto main, `lint_symlinks` failed: two fixtures held a key-less `@anyone` ask on a board with no guide stamp, which now reads as current.**

- **Cause**: the sentinel card (`sent_card`) and the backslash-id ask in `sec_lint_symlinks` are key-less handle-led asks. Under the frozen no-stamp reading such a comment is no question, so `lint-waiting-clears.sh` found nothing (empty output, exit 0).
- **Decided**: the fixtures were wrong, not the code. Both asks now carry the `ask` key (a question on every board, same prose body), so the sentinel still proves the lint read the board.
- **Evidence**: `--only` one at a time on the rebased branch: lint_symlinks 12, lint_ask 17, lint_waiting 23, post_comment 13, migrate 11, arm_pass 42, watch 10, board_writes 24, all passed.
