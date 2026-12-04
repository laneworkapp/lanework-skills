---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:38:56Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:38:56Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Round 2 delta review. Verdict: APPROVE.** All three round 1 notes are fixed, as my own probes show, and the below-the-gate line is still byte-identical to the base; 2 new notes, neither blocking.

- **Stance**: adversarial, set by the lead at dispatch
- **Round**: 2, the delta `78e60c44..aa2f9e09` only
- **Card**: [migrate-asks refuses with a guide line of ? and the wrong remedy when lib.sh cannot be read](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12)
- **Branch**: `card/migrate-lib` at `aa2f9e09`

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:497 @ aa2f9e09` "`if len(parts) == 2 and parts[0].isdigit() else (\"nonum\", parts[-1])`": loosening the part count to let a guide stamped twice through also lets stdout noise from `lib.sh` through. A `lib.sh` that prints one line when sourced (for example a stray `echo hello` at the top) now yields three parts, and a v129 board is refused as "no readable version number" with the app remedy; at `78e60c44` it was the `lib` refusal. Reproduced. Only a hand-broken `lib.sh` reaches it, and nothing is written. If wanted, a sturdier shape: have the shell classify the guide itself (test the `guide_version` result against `^[0-9]+$` inside `sh` and print a tag), so Python never infers the fault from a line count.
2. `skills/migrate/scripts/migrate-asks.py:486 @ aa2f9e09` "`type key_only_asks >/dev/null 2>&1 || exit 3`": the check covers only `key_only_asks`. A `lib.sh` that has it but lacks `guide_gate` still gives a v130 board "guide line is 130, below 130", and one lacking `guide_version` gets the no-number refusal; both reproduced. Same class as round 1 note 2, now narrower. If wanted: `type key_only_asks guide_gate guide_version >/dev/null 2>&1 || exit 3`.

**Checked**

- **Correctness vs done-when (own probes, throwaway board, apply and `--dry-run` each)**:
  - Round 1 note 1: a guide stamped twice, and stamped three times, now gets the no-number refusal with the app remedy; exit 1, or exit 0 under `--dry-run` with the note.
  - Round 1 note 2: the real `lib.sh` minus `key_only_asks`, on a v129 board and on a v130 board, now gets the `lib.sh` refusal.
  - Round 1 note 3: `SKILL.md` step 4 now names the no-number refusal.
- **The `lib` / no-number split, mislabelling nothing new apart from note 1**:
  - Exit 1 with empty output (`exit 1` at the top of `lib.sh`): `lib`.
  - No `ASK_KEY_ONLY_GUIDE`, or a non-numeric gate (`abc`): `lib`.
  - Three or more parts with a numeric gate: no-number (by design for multiple stamps; note 1 for noise).
  - Stderr noise from `lib.sh`: ignored, correct (129 refused as below, 130 passes).
  - A syntax error, no `lib.sh`, or no `bash` on `PATH`: `lib`.
  - A guide with no number, or one that cannot be read (mode 000): no-number.
  - v130: passes.
- **Below-the-gate line**: base `1273b9bc` and `aa2f9e09` on a v129 board, apply run, stderr compared with `cmp`: identical.
- **Fail-before**:
  - Note 1 case: FIXER RUN, red at `78e60c44` with "cannot read lanework/scripts/lib.sh". My round 1 probe gave the same line at `78e60c44`, which the new `! grep -q 'cannot read'` rejects.
  - Note 2 case: OWN RUN by hand. I ran the smoke case's steps (stub `lib.sh` with `ASK_KEY_ONLY_GUIDE=130` and a `guide_version` that returns 1, `ask-key.py` beside the script, a v130 board) against the `78e60c44` script: FAIL, exit 1 with the no-number refusal and the app remedy, no `lib.sh` named. Against `aa2f9e09`: PASS.
  - Because the stub's `guide_version` prints nothing, the old script reads it as no-number rather than "130, below 130". The real-lib scenario at `78e60c44` gives "130, below 130", as round 1 found. Red either way.
  - It cannot pass for a wrong reason: only the `lib` refusal names `lib.sh` without "guide line" or "Lanework app".
- **Test adequacy**: both new cases sit in the same `sec_migrate` block as the round 1 cases and use the same helpers. The block's `ok` line text was not widened to mention them; cosmetic.
- **Project conduct**: smoke case first, then the fix, with plain messages. No board writes on the branch. No guide version number in the added lines under `skills/`. `check-sizes.sh`: 61 rows, 0 wrong. `check-refs.sh`: 290 references, 0 missing.
- **Pass-after**: own run, branch worktree at `aa2f9e09`, `--only migrate`: 14 ok lines, 14 passed (the new cases extend case 14 and add no line).
- **Blast radius**: 4 files (the script, `SKILL.md`, README sizes, `tests/smoke.sh`), as the fixer's record lists; no churn.
- **Population**: every count above comes with its denominator.
