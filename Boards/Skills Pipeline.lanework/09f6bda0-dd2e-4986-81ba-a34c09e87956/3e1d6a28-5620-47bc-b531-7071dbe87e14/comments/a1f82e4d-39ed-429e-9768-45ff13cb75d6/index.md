---
schema: 1
kind: comment
created:  {at: 2026-12-06T12:30:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T12:30:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**Built: row 1, the guide floor, on `main` as `e0139ecd` (with `7301f67b`, `28d9ac16`).**

A script that reads or writes a board refuses one whose guide is below v130 or missing, in one place (`guide_floor`, `lib.sh`). The per-feature gates and the old-form ask paths are gone: 36 files, 512 lines added, 827 removed.

- **Pass after**: full smoke 654 passed on `7301f67b`; `check-sizes` 68 rows, 0 wrong; `check-refs` 327, 0 missing.
- **Departed**:
  - The refusal names the fix in order: open the board in the current app, then `heal`, then `migrate`.
  - Exempt from the floor: `heal`, `migrate` (keeps its own gate), `merge`, the founding scripts, `import`, `sign-board.py`, `lint-stamps.sh`, `commit-board.sh`, `watch-boards.sh`.
  - `lint-ask.sh --old-form` is removed with the gates.
- **Now refused, for the changelog**: any board with a guide below v130; a board with no guide, which includes one founded by script and not yet opened in the app; an old-form question (a leading handle or an `Options:` block in the body).
- **Limit seen**: the scenario set no longer reads 30 of 30 on `main`, with or without this row. Same runner, three runs each: 26 of 30 without the floor, 23 of 30 with it. The widest gap was the approval scenario, so I ran it eight times on each tree: 2 of 8 passed on both. The floor is not the cause. What moved `main` off the baseline is not found yet.
- **Runner fixed on the way** (`28d9ac16`): two checks gave false failures, one firing whenever another session wrote to this repo's boards, one missing skills read through `cd … && cat`. Checked against five kept transcripts.
- **Not verified**: the floor on a real board below v130; smoke covers it on throwaway boards only.

Rows 2 to 7 wait on the baseline drift: a row that moves rules cannot be judged against a set that fails before the row.
