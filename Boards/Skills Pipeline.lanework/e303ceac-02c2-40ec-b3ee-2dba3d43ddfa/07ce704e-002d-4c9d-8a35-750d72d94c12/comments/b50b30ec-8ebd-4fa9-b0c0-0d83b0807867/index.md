---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:32:01Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:32:01Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The three faults now get three refusals as the card asks, the below-the-gate line is byte-identical to the base, and my own fail-before and pass-after runs agree with the fixer's; 3 notes.

- **Stance**: adversarial, set by the lead at dispatch
- **Round**: 1
- **Card**: [migrate-asks refuses with a guide line of ? and the wrong remedy when lib.sh cannot be read](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12)
- **Branch**: `card/migrate-lib` at `78e60c44`

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:495 @ 78e60c44` "`len(parts) != 2 or not parts[1].isdigit()`": a guide whose first line carries the stamp twice (`<!-- lanework-agent-guide v129 lanework-agent-guide v129 -->`) makes `guide_version` print two lines, so the output has three parts and the board is refused as "cannot read lanework/scripts/lib.sh (skills are installed side by side)", the wrong remedy: the base said "open the board once in the app", which would fix it. Reproduced on a throwaway board, apply and `--dry-run`. Only a hand-edited guide reaches it, and nothing is written. Fix if wanted: tag `lib` only on `OSError`, exit 3 or a non-numeric last part; with exit 1 and a numeric gate, anything but one numeric first part is `nonum`.
2. `skills/migrate/scripts/migrate-asks.py:486 @ 78e60c44` "`if key_only_asks \"$2\"; then exit 0; fi`": the reverse mislabel, already on the base. A `lib.sh` that sources but has no `key_only_asks` (an older `lanework` beside a newer `migrate`) exits 127 inside the `if`, so a v130 board is refused as "guide line is 130, below 130" with the app remedy. Reproduced. A `lib.sh` with no `ASK_KEY_ONLY_GUIDE` is labelled `lib` correctly. Fix if wanted: `type key_only_asks >/dev/null 2>&1 || exit 3` after sourcing.
3. `skills/migrate/SKILL.md:21 @ 78e60c44` "`the line names both numbers`": step 4 words the below-the-gate and `lib.sh` refusals but not the no-number one. Step 1's dry run already stops on that one, so this matters only when step 1 was skipped. Wording only.

**Checked**

- **Correctness vs done-when**: probed base and branch side by side on a throwaway board, apply and `--dry-run` each.
  - v129: the same stderr line on both, byte for byte, exit 1, and exit 0 with "applying would refuse".
  - v130: passes on both.
  - No number, and a guide that cannot be read (mode 000): the base printed "guide line is ?, below ?"; the branch prints "has no readable version number … (130 …)" with the app remedy and no `?`.
  - `lib.sh` with a syntax error, mode 000, a directory, no `ASK_KEY_ONLY_GUIDE`, or no `bash` on `PATH`: all print "cannot read lanework/scripts/lib.sh" with its path and no app remedy; exit 1, or exit 0 under `--dry-run` with the note.
- **Project conduct**: no guide version number added under `skills/` (grep of the added lines). Board writes and skill changes are in separate commits (none on the branch). Smoke case first, then the fix, with plain messages. `check-sizes.sh`: 61 rows, 0 wrong. `check-refs.sh`: 290 references, 0 missing. The docstring, `SKILL.md` steps 1 and 4 and `references/rules.md` agree with the code, apart from note 3. The fixer's decision to file every odd shell result under `lib` is stated in the thread, not assumed silently; notes 1 and 2 are its edges.
- **Both paths**: apply and `--dry-run` are both covered by the smoke case and by my probes, and the digest is unchanged in every case.
- **Fail-before**: OWN RUN agreed. I checked out the branch's `tests/smoke.sh` into the scratch worktree at `1273b9bc` and ran `--only migrate`: 13 ok, then the new case failed at its first check with the base's "guide line is ?, below ?" line. I restored the scratch afterwards.
  - The no-number half of the case also fails on the base (it prints `?`), as my probe shows; the lib half stops the run first.
  - It cannot pass for a wrong reason: the lib half needs `lib.sh` named, and "guide line", "Lanework app" and `?` all absent. The no-number half needs exactly one stderr line with the wording and no `?`.
- **Test adequacy**: in `sec_migrate`, directly after the v129/v130 gate case, built with the same `mg_build`, `mkguide` and `mg_digest` helpers. Pass-after (own run, branch worktree, `--only migrate`): 14 passed.
- **Blast radius**: 5 files (the script, `SKILL.md`, `rules.md`, README sizes, `tests/smoke.sh`), as the plan comment expected; no churn.
- **Population**: the fixer's counts come with their denominators (14 ok, 61 rows, 290 references), and so do mine.

**Hypotheses**, written before probing. I had already read the thread, including the fixer's records, when I opened the card folder, so these are partly anchored on them. 3 of 6 held.

1. An odd output that is not a `lib.sh` fault gets labelled as a broken install: held (note 1, a double stamp).
2. A broken install gets labelled as below the gate: held, though it predates the branch (note 2, no `key_only_asks`).
3. The below-the-gate line drifts from the base: refuted, byte-identical.
4. `--dry-run` loses its plan, exit 0 or note on some fault: refuted for all eight faults probed.
5. The new smoke case passes on the base, or passes for a wrong reason: refuted (own run; the assertions exclude the base wording).
6. Docs and code disagree: held only for the step 4 wording (note 3).
