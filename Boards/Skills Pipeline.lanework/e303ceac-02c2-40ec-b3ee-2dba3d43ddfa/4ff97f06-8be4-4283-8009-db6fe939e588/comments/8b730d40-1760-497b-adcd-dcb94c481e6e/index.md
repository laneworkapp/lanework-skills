---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:12:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:12:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence, round 2 (fixer), branch `card/read-last` at 14c86020**

- **Commit A** (4541fe08, tests only): three cases in `arm_pass`. Red at A (measured, `build/read-last/r2-before.txt`): `non-string last title and cite-as: read-board.sh [Q1: Real] (want '7: 2027'), arm-pass.sh [2027] (want 2027)`. The lane and Approved-pick cases are coverage: green on the current scripts, reached once the first case passes.
- **Commit B** (14c86020): `read-board.sh` `title_of` and `cite_of` take the fallback from the last span of a parsed file (`raw`), `fm_value` only for an unparsed one; the `fm_last` comment in `lib.sh` now names only `order`.
- **Mutants** (measured, scratch copy outside the worktree, `--only arm_pass`): `arm-pass.sh` lane-order read reverted to `fm_value` goes red (`arm-pass.sh arm rows [Shaping/second|...` with Approved later, want Approved first); the Approved-pick read reverted goes red (`arm rows [Approved/P1|...`, want `Approved/P2`). Raw: `mut-lane.txt`, `mut-pick.txt`.
- **After** (measured): `arm_pass` 55 passed; `--only arm_pass,founding,lease,cite_as,watch,static,versions` 168 passed, exit 0; `check-refs.sh` 290 references, 0 missing; `check-sizes.sh` 61 rows, 0 wrong. Raw: `r2-after-all.txt`.
- Not touched, per the round brief: CRLF in `fm_value`/`fm_last`, `cite_of` in `lib.sh`, `title :`.
