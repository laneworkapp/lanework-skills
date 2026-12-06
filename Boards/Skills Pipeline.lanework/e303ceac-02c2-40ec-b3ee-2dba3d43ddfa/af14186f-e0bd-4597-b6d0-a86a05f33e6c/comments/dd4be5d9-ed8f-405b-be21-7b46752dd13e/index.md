---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:51:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T08:51:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL (build): build the body as approved, from `main` now; the scope is right and nothing in flight touches a line it edits.**

Read at `main` `35482cdf`, nothing run. `land-3` adds no hunk inside `sec_start_card` and none to `start-card.sh` or its docs section.

- **Approach**: one `cat` of `--comment` into a `mktemp` file, straight after the readable check, with `cat`'s own stderr dropped, as `post-comment.sh` does for `--body` since `d858ecf6`. The first-line test and `post-comment.sh --body` read the copy. After the copy, the caller's path appears only in messages.
- **Not**:
  - No `lib.sh` helper for the copy: `land-3` holds `lib.sh`.
  - No edit to `post-comment.sh`, and none to a docs exit row: a directory stays exit 1 under "an unreadable `--comment`".
  - No helper or fixture outside `sec_start_card`: a hunk outside a section makes the run `full`. The section builds its own bodies, each opening with a START line.
  - No assertion of empty stderr on the large START: `post-comment.sh` warns on its word count.
- **Split and order**: one worker, one branch, `fix-start-comment`. Whichever of this and `land-3` lands second rebases `tests/smoke.sh`.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff changes what `cleanup` undoes, the order of its `wait`, or any exit code.
- **Verify**:
  - The body's table, red first in its own commit: the four pipe and `/dev/stdin` cases and the directory message red, the no-START pin green, nothing else changed.
  - No file of the script's left in the section's `TMPDIR` after a success, a refusal before the stake, a failed stake, and a signal during the stake and during the record.
  - `tests/scope.sh main` on the branch, then `tests/smoke.sh --only` its line: `start_card`, `lease`, `lint_leases`, `board_writes`, `braces`, `commit_board`, `founding`, `headers`, `label_kinds`, `signature`, `usage_guard`, `static`.
  - `tests/scope.sh --check` clean with no map edit.
- **START**: Scope = the body, no additions. Verify = the cases red first, then the scope sections. Where = branch `fix-start-comment`, its own worktree.
- **Open calls**: none
- **Back if**:
  - The copy cannot be removed after `cleanup`'s `wait` without changing what the undo does.
  - An existing `sec_start_card` case must change, or the pin is red on `main`.
  - The fix needs `lib.sh`, or `tests/scope.sh` prints `full`.
  - A `post-comment.sh` message that can be reached names the copy's path.
