---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:18:38Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T12:18:38Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Both missing pieces now give one stderr line, empty stdout and exit 2, and both new cases fail on the merge-base script, measured in the reviewer's own run; 0 notes.

- **Stance**: adversarial (the lead's brief named uncertainties to probe: the tool-link `PATH` and a hand-only fail-before for the second case)
- **Round**: 1
- **Card**: [read-board.sh fails silently without python3 or heal-board.py](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403b357e-6456-4717-890b-4eba2e11832e)
- **Branch**: `card/batch-2` at `fb1238ca` (this card: `788b87a5`)

**Blocking**: none.

**Notes**: none.

**Checked**

- **Correctness vs done-when**: measured, own run on a throwaway pipeline board, merge-base script against branch script.
  - `python3` hidden (`PATH` = links to `dirname sed awk tr cat perl grep basename`, run with `/bin/bash`): merge-base rc 127, bash's `python3: command not found`; branch rc 2, stdout 0 bytes, stderr exactly `read-board.sh: python3 not found`.
  - `heal-board.py` missing (`read-board.sh` and `lib.sh` copied alone): merge-base rc 1, a 6-line traceback ending `FileNotFoundError`; branch rc 2, stdout 0 bytes, 1 stderr line `read-board.sh: cannot read <dir>/heal-board.py: install the skills side by side`.
  - Not a board: rc 1 on both. A normal read: byte-identical output on both (same `shasum`).
  - Header exit line lists the new cause.
- **Project conduct**: guards sit after the not-a-board check, as the card says; exit 2 reuses the existing code; plain commit message.
- **Both paths**: both faults guarded and each has its own case; the other Python starters (`priorities_of`, `sign-board.py` callers) are out of scope per the card's Risks.
- **Fail-before**: OWN RUN agreed with FIXER RUN for the `python3` case (`card2-fail-before.txt`, rc 127); for the library case the fixer showed it by hand, and the own run above confirms rc 1 with a traceback, so the case's `rc = 2` and one-line assertions fail there.
- **Uncertainty (b), the tool-link `PATH`**: it cannot pass for the wrong reason: the case asserts the exact stderr string, which only the new guard prints; a missing tool in the list would fail it loudly with a different message. `/bin/bash` on this machine is 3.2.57; the case ran green under it.
- **Test adequacy**: the two cases sit beside the other read-board cases in `sec_arm_pass` and follow their `RC=0; ... || RC=$?` shape.
- **Blast radius**: `read-board.sh` (3 lines) and `tests/smoke.sh` (10 lines), as planned.
- **Population**: `--only arm_pass` on the branch, 45 passed, 0 failed.

**Hypotheses**, written before reading the fixer's raw output. 0 of 3 broke it.

1. The guard might run before the not-a-board check, turning a bad path into exit 2: refuted by the diff and by rc 1 on a missing board.
2. The `PATH` case might pass because `lib.sh` dies earlier with some exit 2: refuted, the exact-string assertion.
3. `LIB_DIR` might point at the original skills folder for a copied script: refuted, `lib.sh` derives it from its own location; the copy's message names the copy's folder.
