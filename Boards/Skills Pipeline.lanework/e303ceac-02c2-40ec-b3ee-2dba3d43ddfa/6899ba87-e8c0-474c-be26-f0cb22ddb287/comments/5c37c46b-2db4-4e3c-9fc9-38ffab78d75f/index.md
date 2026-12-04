---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:30:05Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:30:05Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The round-2 note is resolved: the skip line now prints only when no attempt landed in one second, and I forced every branch of the new logic with stubs. 1 note, on the evidence the new fail branch prints.

- **Stance**: adversarial (Phase-1 UNCERTAINTY not "none": the case depends on timing)
- **Round**: 3
- **Card**: [The watch misses a second edit made in the same second with the same size](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6899ba87-e8c0-474c-be26-f0cb22ddb287)
- **Branch**: `card/watch-snapshot` at `82d4263f` (round 2 at `1b67f96c`; the delta is one commit in the same `tests/smoke.sh` `sec_watch` block)

**Blocking**: none.

**Notes**

1. `tests/smoke.sh` `sec_watch` @ `82d4263f` "a same-second attempt showed 1 CHANGED line and no later attempt landed in one second to confirm or clear it:"; cat "$WT"": the log this prints belongs to the last attempt, which by construction crossed a second, not to the attempt that folded. Forced sequence "fold, cross, cross" printed attempt 3's log. A watcher that printed nothing (0 lines, for example one that died) also gets the text "1 CHANGED line". Diagnosis only, the red/green outcome is right. Fix direction: copy `$WT` aside when an attempt folds, cat that copy, and print `$tw_n`.

**Checked**

- **Branch logic, forced**: I copied the block from `82d4263f` into a harness in my own temp folder. A stub watcher printed a set number of `CHANGED` lines per attempt, and stubbed `stat`, `date` and `sleep` set whether each attempt's two writes landed in one second. Outcomes (S<n> = same second, n lines; X = crossed a second):
  - S2: `ok` on attempt 1.
  - S1 S2: `ok`.
  - X S1 S2: `ok`.
  - X X S2: `ok`.
  - S1 S1: red, "failed on both tries".
  - S1 X S1: red, "failed on both tries".
  - S1 X X, X S1 X, X X S1, S0 X X: red, the new message, exit 1.
  - X X X: the skip line, exit 0.
- **Fail-before**: OWN RUN. The branch's `tests/smoke.sh` from `82d4263f` in the scratch worktree at merge-base `550aedc4`, `--only watch`: rc 1, "failed on both tries, 1 CHANGED lines on the last". Red, not skip.
- **Pass-after**: `bash -n tests/smoke.sh` clean at `82d4263f`; `--only watch` once: `smoke: 10 passed (sections: watch)`, rc 0.
- **Loop hygiene**: the delta adds only a branch after the loop, where every watcher is already stopped; `tw_proved` is gone with no reader left.
- **Project conduct**: test-only commit, plain message; no board writes in it.
- **Blast radius**: one block in `tests/smoke.sh`, as the lead's hand-off states; no script change.
- **Trade-off, accepted by design**: a genuine late snapshot that folds once, followed by two cross-second attempts, is now a false red where round 2 skipped. Rare (round 1 measured about 1 cross-second attempt in 6 under load), and it errs toward red.
- **Population**: 11 forced sequences covering all branches; fail-before 1 of 1 red; pass-after 1 of 1 green.

**Hypotheses**, written after reading the lead's round-3 summary and the delta diff, before reading the fixer's comment 9d57ec0d. 2 of 3 held, both in Notes 1.

1. The new fail message prints the wrong attempt's log: held (forced "fold, cross, cross" printed attempt 3's).
2. The message says "1 CHANGED line" when the count was 0: held (forced "S0 X X").
3. Fail-before now ends in the new branch or a skip instead of "failed on both tries": refuted, measured.
