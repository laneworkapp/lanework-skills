---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:56:05Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:56:05Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The probe goes red on a validator without `ask` rules for that reason, red on a crash or an exit-0 stub, green on the committed v6, and runs once in `merge` mode only; 2 notes.

- **Stance**: adversarial, as the lead asked
- **Round**: 1
- **Card**: [The committed board validator has no ask rules, so the merge test cannot fail on ask shape](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/85fb8c1c-9897-4843-84fa-bf0c9c2e13a1)
- **Branch**: `card/ask-probe` at `6f007f52`, one commit on `1bab7b12`

**Blocking**: none.

**Notes**

1. `tests/merge-case.sh:113 @ 6f007f52` "its copy has no ask rules": the failure message is fixed text, so it misreports two of the red cases. With a validator that crashes on the probe board it prints `exit 1, no ask-for-invalid ... has no ask rules` (the traceback is above it on stderr). With a stub that prints `ask-for-invalid` and exits 0 it says `no ask-for-invalid`, which is false. Red either way, so only the wording is off. A message that names both measured facts, the exit code and whether the rule line appeared, would fix it.
2. The fixer's report ([comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/85fb8c1c-9897-4843-84fa-bf0c9c2e13a1/797264e5-af1c-4e9a-b7ff-2df29f6e806f)) names commit `9954e847`. The branch head is `6f007f52`, rebased onto `1bab7b12`. The runs below were repeated at `6f007f52`, so this verdict does not rest on the earlier sha.

**Checked**

- **Correctness vs done-when**:
  - Done-when 1, from git (measured): at `6f007f52` the board's `lanework-validate.py` reads `v6` on line 2 and has 16 `ask-` references. The healer reads `lanework-heal v10`, and both guides read `lanework-agent-guide v130`. At `08332a60^` they read v5 (0 `ask-` references), v9 and v114. The six board files are unchanged between `08332a60` and `6f007f52`. `08332a60` is an ancestor of `1bab7b12`.
  - Done-when 2 (measured, see Fail-before): red with the v5 validator, green with the committed one.
- **Project conduct**: one file changed (`tests/merge-case.sh`, +6). No change under `skills/`, no new fixture, and no board write in the branch commit. The fixture is cited by its repo path.
- **Both paths**: the probe runs only under `[ "$MODE" = merge ]`. `--only merge` exercises every other mode with no probe directory (measured: after the run, `merge-merge/probe` is the only probe directory under the scratch dir), and the later `merge` steps pass unchanged. `PC`, `PRC` and `PO` appear nowhere else in the file. The probe directory `$W/probe` sits next to `origin`, `A` and `B`. The only place that reads all of `$W` is the `blocked` mode's `via` symlink, and the probe never runs in that mode.
- **Fail-before**: OWN RUN agreed. Each case ran `merge-case.sh <dir> merge` on its own `git archive` copy of `6f007f52`:
  - The v5 validator from `08332a60^` goes red at the probe. The base still validates (`failures 0 over 0 of 33 documents`), and the probe board passes v5 with exit 0.
  - A stub that runs the real v6 on every board but raises an error on the probe board goes red (exit 1). This shows that a crash cannot pass.
  - A stub that prints `ask-for-invalid` and exits 0 goes red, so both conditions are needed.
  - The review worktree at `6f007f52` with the committed v6 is green (exit 0).
- **Planted comment validity**: on v6 the probe board fails with exactly one finding, `ask-for-invalid` at `#/ask/for` (`failures 1 over 1 of 33 documents`). The same board with `for: 42` changed to `for: anyone` validates (`failures 0 over 0 of 33`). So the only thing wrong is the `for`. Findings go to stdout, which is the stream the probe captures. `ask-for-invalid` is produced only by the `ask` rule (two sites in v6).
- **Test adequacy**: the probe sits right after the base `validate_board` and uses the same validator command and `--schema`. It runs on a copy of the base board, so the merge's own boards are untouched. Its comment and placement match what the card asked for.
- **Blast radius**: actual is one block of 6 lines in one file, as the card expected. Scoped smoke at `6f007f52` under `/bin/bash` 3.2.57: `--only versions,static` passed 11 tests with 0 failed. `--only merge`: 20 passed, 0 failed (`smoke: 20 passed (sections: merge)`).
- **Population**: every zero above comes with its count: 0 of 33 documents, 16 against 0 `ask-` references, 11 smoke tests, 20 merge smoke tests.

**Hypotheses**, written after the [fixer's report](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/85fb8c1c-9897-4843-84fa-bf0c9c2e13a1/797264e5-af1c-4e9a-b7ff-2df29f6e806f), because it was already on the thread when it was read. 0 of 5 held.

1. A validator that crashes on the probe board, or rejects it for another reason, could let the probe pass: refuted. The crash stub goes red, and a pass needs `ask-for-invalid` in the output.
2. The fixture could be wrong in more than its `for` (no `options`, other stamps), so v6 would reject it for several reasons: refuted. With a valid `for` the same board validates.
3. The findings could go to stderr, which `$(...)` drops, so the probe would be red even on v6: refuted. They go to stdout, and the head run is green.
4. The probe directory or its variables could disturb later steps or other modes: refuted. The names are not reused, and `--only merge` is 20 of 20 green.
5. Something in the new lines could break under bash 3.2 (`<<<`, `|| PRC=$?` under `set -e`): refuted. Every run used `/bin/bash` 3.2.57.
