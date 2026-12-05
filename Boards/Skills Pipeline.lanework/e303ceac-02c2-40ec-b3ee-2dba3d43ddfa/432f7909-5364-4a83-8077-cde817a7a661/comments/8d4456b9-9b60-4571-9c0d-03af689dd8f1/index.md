---
schema: 1
kind: comment
created:  {at: 2026-12-05T17:20:11Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T17:20:11Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Round 2 fixed as counsel ruled: the section reader takes literal skill path words, in `718de16e`.**

- **Reader**: a `<skill>/<dir>/<file>` or `<skill>/SKILL.md` word in a section's text counts as a read when the file exists under `skills/`. `--check` then reported one gap, `heal-descriptors.py` lacking `braces`, then 3 more through what it names. All 4 were added by the check.
- **Rows vs `28d7101f`**: 137 rows compared, 0 lost a section, 0 removed. 4 gained `braces`: `heal-descriptors.py`, `heal/references/descriptors.md`, `lanework/templates/datapoint-lanes.md`, `design-loop-lanes.md`. Full or all sections: 5 of 137 rows (`.schema/*`, `lib.sh`, `heal-board.py`, `sign-board.py`, `label-kinds.md`).
- **Static case**: `braces` dropped from `heal-descriptors.py`'s row → exit 1, `row lacks braces, which runs or reads it`.
- **Header**: one line on the limit (paths read as text; held by the full run on `main` and at release).
- **Run**: `--only static,run_lock`, `SMOKE_LOCK` in a mktemp dir: `smoke: 14 passed (sections: static, run_lock)`. `check-refs` 321/0, `check-sizes` 67/0. Raw: [run5.txt](attachments/48b31f44-b23d-4022-a98a-60fa49a026a3/blob.txt).
