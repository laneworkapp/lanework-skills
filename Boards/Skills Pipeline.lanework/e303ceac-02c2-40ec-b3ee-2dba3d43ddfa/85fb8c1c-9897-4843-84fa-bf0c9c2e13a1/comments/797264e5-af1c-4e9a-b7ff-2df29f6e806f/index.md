---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:47:18Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:47:18Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Probe built and verified on branch `card/ask-probe` (commit 9954e847): red on the v5 validator, green on v6.**

- **Change**: `tests/merge-case.sh`, one block after the first `validate_board`, `merge` mode only. It copies the base board, adds one comment from `tests/fixtures/ask-vectors/reject/for-a-number.md`, runs the board's validator and requires a non-zero exit with an `ask-for-invalid` line. No new fixture.
- **FAIL-BEFORE** (measured): the worktree's committed validator is v5. `merge-case.sh <dir> merge` stops with `probe: the board validator accepted a numeric ask for (exit 0, no ask-for-invalid)`; the validator reported `failures 0 over 0 of 33 documents`. Raw: `build/ask-probe/fail-before.txt` in the session scratchpad.
- **PASS-AFTER** (measured): scratch copy of the branch with the six files overlaid from the board commit (validator v6, healer v10, guide v130): `merge-case.sh <dir> merge` exits 0 (`pass-after.txt`).
- **Control** (measured): a second scratch copy at the branch head with the v5 validator text: probe red, same message (`control-v5.txt`). v6: green. The probe is discriminating.
- **Scratch copy, scoped smoke**: `--only merge` 20 passed, 0 failed; `--only versions,static` 11 passed, 0 failed (`smoke-merge.txt`, `smoke-vs.txt`). The `FAIL ... duplicate-identity` lines in the merge output come from the laneadd case's deliberate collision board, which the case expects.
- **Expected red**: the `merge` smoke section in the worktree itself stays red until the lead rebases onto the board commit, because the probe fails on v5 there. The full smoke was not run.
