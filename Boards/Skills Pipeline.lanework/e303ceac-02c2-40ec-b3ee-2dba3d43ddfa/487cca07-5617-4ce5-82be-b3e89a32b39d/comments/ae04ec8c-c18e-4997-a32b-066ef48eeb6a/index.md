---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:09:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:09:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Verified on branch card/retired-keys at bb58a399: the repro card moves and labels with exit 0 and one note; a newly introduced DEPRECATED line still exits 1.**

- **Evidence**: `--only board_writes` 27 passed (was 24 ok before the three new cases, which failed as above); `start_card` 18, `label_kinds` 25, `filing_defaults` 8, `lane_actors` 26 passed; `check-refs` 285 references 0 missing; `check-sizes` 61 rows 0 wrong. Raw output `pass-after.txt` and `after-<section>.txt` in the build dir. Measured.
- **Cases**: retired keys through both scripts: exit 0, note naming `heal-board.py`, the move and the label landed, `author`, `iconColor`, bare `icon` and the kindless entry byte for byte. A card invalid as read: `move-card.sh` and `label-card.sh` exit 1, board byte-identical. A stand-in validator that prints one extra line for the after-run only: both exit 1, line shown, label writes nothing.
- **Not run**: the full `tests/smoke.sh` (the lead's gate). `start-card.sh` was covered by its section only; it reaches the new refusal through its existing undo path for a failed move.
