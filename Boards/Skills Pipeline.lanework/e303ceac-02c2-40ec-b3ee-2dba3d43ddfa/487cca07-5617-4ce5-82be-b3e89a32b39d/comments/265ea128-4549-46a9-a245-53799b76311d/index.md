---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:18:17Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:18:17Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Review round 1, blocking 1 fixed: the retired-key notes no longer change the exit when stderr is closed.**

- **Cause**: both notes were bare `echo ... >&2` under `set -e`; with `2>&-` the write failed, so `move-card.sh` exited 1 after the move and `label-card.sh` exited 1 with nothing written.
- **Fix**: each note now runs as `( trap '' PIPE; echo ... >&2 ) || true`, the pattern of the unstaked note. New `sec_board_writes` case: a retired-key card labelled and another moved with `2>&-` give exit 0, the path on stdout, the label and move landed.
- **Evidence**: FAIL-BEFORE at bb58a399: `--only board_writes` 27 ok, then "label-card.sh on a retired-key card with stderr closed: want exit 0 ... (rc 1, out '')". After: `board_writes` 28 passed, `start_card` 18, `label_kinds` 25. Raw output `fail-before-2.txt`, `after2-*.txt` in the build dir. Measured.
