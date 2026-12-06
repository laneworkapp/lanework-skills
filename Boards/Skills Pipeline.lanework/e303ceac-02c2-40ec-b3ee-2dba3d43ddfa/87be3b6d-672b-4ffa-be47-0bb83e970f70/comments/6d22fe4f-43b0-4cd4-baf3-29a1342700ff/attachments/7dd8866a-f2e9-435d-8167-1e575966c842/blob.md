# Walk: fix-label-read at f6e793fa (card 87be3b6d)

- **Context**: card body, shaper, two counsel records (change, then ready), START, fixer plan and fixer result read. Counsel rulings (flag-gated guard, ValueError added, write guarded, no bare except, heal-board.py untouched) are followed. No linked sibling duplicates this work.
- **Diff from the merge-base**: base `e757ad9f` (main), commits `9ddd217b` (test only, red) and `f6e793fa` (fix). Five files outside Boards: `lib.sh` +25/-10, `label-card.sh` +3/-2, `smoke.sh` +36, two docs one row each.
- **Correctness vs done-when**:
  - Confinement: `union_labels` changes are all behind `card_errors`, which is `()` without `--card`. `except ()` catches nothing, so a bare call re-raises as before. The `labels is not a list` line uses `(card or staged)`, so it is unchanged without the flag. Only caller passing `--card` is `label-card.sh`; `file-card.sh` and `union_lane_defaults` (lib.sh) call without it.
  - Messages: `union_labels: <card>: unreadable card: <reason>` and `...: cannot write the card: <reason>`; OSError uses `strerror` alone so no staged path. Reasons read for parser, decode and encode errors carry no path. Test asserts exactly two stderr lines and no `work-label.`.
  - Own run, throwaway pipeline board, no session id: ` #` flow entry, `labels: nope`, `\ud800` all exit 1, one line naming the card, `label-card.sh: nothing written`, card unchanged (cmp).
  - Docs: `docs/scripts/work.md` exit-1 row and `docs/scripts/lanework.md` `union_labels` row (adds `[--card <path>]` and its meaning) match the code and the script header.
- **Project conduct**: stage-by-path, board writes separate from skill changes (two commits, none on Boards); telegraphic header comments; no `__pycache__` (`python3 -B`); no assumed facts.
- **Both paths**: with flag and without both handled; the unflagged path is deliberately the old behavior, per the card.
- **Fail-before**: FIXER RUN checked against the fixer's attachments. Own smoke run not completed: blocked on the run lock. The test commit `9ddd217b` is test-only, giving red-then-green order on the branch.
- **Test adequacy**: block sits inside `sec_board_writes` (lines 5211-5711 at `f6e793fa`), one contiguous hunk after the existing label-card cases, two `ok` lines (15 shapes; readable card still labelled). Helpers `ur_run`, `ur_labels`, `ur_raw` follow neighbours' `lb_*` naming. Assertions: exit 1, card unchanged, empty stdout, two stderr lines, one line naming the path and reason, last line fixed, no Traceback or staged path. A wrong fix (no guard) would fail on the Traceback and the line counts.
- **Blast radius**: matches the card's Files list exactly; no unexplained churn.
- **Population**: 15 shapes = 13 unreadable + `labels` not a list + lone surrogate; counted by `URN = 15` in the test.
