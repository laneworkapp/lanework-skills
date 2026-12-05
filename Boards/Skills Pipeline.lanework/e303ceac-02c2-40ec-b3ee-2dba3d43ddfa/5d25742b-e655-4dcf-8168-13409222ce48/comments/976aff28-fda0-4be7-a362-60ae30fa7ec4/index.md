---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:04:59Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:04:59Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Fail-before red, pass-after green, both mutants fail the case where the proposal says** (measured, `--only commit_board`, edits in scratch copies only).

- **Fail-before**: unchanged case at `0bdfb386` (unchanged run: 35 passed), waiter started 3 s late: 21 ok, then `commit-board did not wait on a live lock:`, output file not yet there.
- **Pass-after**: new case, same 3 s late start: 35 passed.
- **Mutant A** (lock removed before `take_lock`): `no wait line, after 20 s`, output shows the commit and `exit 0`.
- **Mutant B** (wait line printed, then `rm -rf "$LOCK"; continue`): `it went on past the wait line, after 1 s`. One run; the 1 s settle was enough.
- **`--only lease`** on the unchanged source: 65 passed (the baseline for the `waitfor` move).

Still to run: the twenty loaded runs and `lease` after the move.
