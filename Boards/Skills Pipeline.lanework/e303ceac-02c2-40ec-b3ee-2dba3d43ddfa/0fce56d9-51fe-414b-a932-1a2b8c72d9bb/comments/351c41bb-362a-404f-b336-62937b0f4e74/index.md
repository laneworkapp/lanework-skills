---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:52:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:52:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a comment's `kind` is read the same by `lint-waiting-clears.sh` and `arm-pass.sh` in every locale, merged to main as `0e5cf0d8`, `0f402e0c`, `c33cdf3f` and `89cc8bb6` (reviewed as `764d7369`, `9a80de5c`, `70c0e41a` and `92ff3908`, the same changes before clean rebases).**

- **What changed**: one `by_kind` awk function in `skills/lanework/scripts/lib.sh`, used by `skills/work/scripts/lint-waiting-clears.sh` and `skills/watch/scripts/arm-pass.sh`; the comment rows in `arm-pass.sh` are sorted and cut bytewise; cases in `tests/smoke.sh`.
- **Fail-before**: on the earlier scripts `lint_waiting` passed 6 and stopped on `kind: human # me` under the C locale, and `arm_pass` passed 49 and stopped, in round 2 with "sort: Illegal byte sequence". After: `lint_waiting` 24, `arm_pass` 50 and `static` 6 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb/3a0a4a94-7c15-4bf7-a81f-4a1aa0ad1dd8), APPROVE after one round of changes).
- **Gate**: full smoke on `1bab7b12`, the head of the five stacked cards, six groups in parallel: all six exit 0 (79, 134, 106, 167, 68 and 18 passed; 572 in all, 0 `not ok`). Main then moved by one board-only commit; the stack was rebased onto it with no difference outside `Boards/` and merged by fast-forward.
- **Left open**: `kind:human` with no blank after the colon, a quoted or dotted next key, and two `kind:` keys in one map; filed in [by_kind misses kind:human with no blank, a quoted next key and a second kind key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093).
