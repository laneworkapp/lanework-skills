---
schema: 1
kind: comment
created:  {at: 2026-12-01T04:21:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-01T04:21:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
Fixer report (Phase 2), branch `boards-first`, commit c3efd2e0.

VERIFICATION: GREEN

What changed (4 files):
- `skills/lanework/references/finding.md`: table now Boards (preferred) / Lanework (accepted alternative) / Pitlane (legacy); loop `for f in Boards Lanework Pitlane;`; new board goes to the first folder that exists, else `Boards/`; legacy offer moves `Pitlane/` to `Boards/`. "Never fires" line now reads: not when `Boards/` or `Lanework/` holds a board there, never on either alone. Symlink note now names `~/Boards` or `~/Lanework`.
- `tests/smoke.sh` static section: wants `Boards/` before `Lanework/` and loop `Boards Lanework Pitlane`; comment, messages and ok line reworded.
- `README.md`: folder convention paragraph and the closing paragraph; finding.md row 386 to 388; lanework total 5,969 to 5,971 (summary table and total row).
- `CLAUDE.md`: discovery board line names `Boards/`.

Measured:
- Fail-before: new smoke `--only static` against the old finding.md fails with "finding.md must name Boards/ before Lanework/". On the new finding.md it passes.
- Scratch repo (mktemp) with `Boards/A.lanework` and `Lanework/B.lanework`: the find loop copied from finding.md lists Boards/A first, then Lanework/B.
- `smoke.sh --only static,founding,discovery,plan`: 77 passed. `check-sizes.sh`: 59 rows, 0 wrong. `check-refs.sh`: 270 references, 0 missing. Full smoke not run, as instructed.
- No other file under `skills/` names a preferred folder (grep for Lanework/, Boards/, Pitlane outside finding.md: no hits).

Differs from card: none. `tests/merge-case.sh` untouched.

Changelog draft: Boards are now kept in a Boards folder by default; Lanework and older Pitlane folders are still found.
