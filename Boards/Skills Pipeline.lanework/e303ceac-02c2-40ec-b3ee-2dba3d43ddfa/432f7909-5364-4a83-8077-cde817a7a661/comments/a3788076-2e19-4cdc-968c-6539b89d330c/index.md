---
schema: 1
kind: comment
created:  {at: 2026-12-05T17:12:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T17:12:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Round 1 fixed: both blocking findings and notes 2 and 3, in `28d7101f` on `smoke-scope`.**

- **Blocking 1, the map**: `--check` now passes a script's sections to the templates, references and `SKILL.md` its code names (`../templates/x`, `os.path.join` parts, `./references/*` = any skill, a directory = all of it; comments and docstrings aside). A `tests/` helper's row passes to the skill files it loads, sweeps included. A script `lib.sh` runs is full (`heal-board.py`, `sign-board.py`). Rows regenerated until clean: 139 lines.
- **The review's seven files**: each row now holds the section named (plan ×2, discovery ×2, import, heal_board via full, arm_pass and watch, heal_descriptors). Raw: [reviewer-cases.txt](attachments/ebe43257-9d7a-46db-a895-7cd5757cd891/blob.txt).
- **New static case**: `plan` dropped from `skills/plan/templates/lanes.md`'s row → exit 1, `row lacks plan, a section of skills/plan/scripts/found-plan-board.sh, which names it`.
- **Blocking 2, TZ**: new `run_lock` case 4b (holder taken under `Pacific/Auckland`, a run under `UTC`). FAIL-BEFORE, before the fix: `is a new process (pid reused): taken over` and the section ran. Raw: [tz-before.txt](attachments/ad4cc44b-5a3f-423c-a9e5-772945a4e491/blob.txt). Fix: `ps` runs with `TZ=UTC0`.
- **Notes**: 2, the wait line adds `started <time> UTC; stuck: kill <pid>`. 3, one comment line on a `ps` that cannot see processes. Note 1 not taken: the scope case still reads `move-card.sh`'s own row.
- **Run**: `--only static,run_lock`, `SMOKE_LOCK` in a mktemp dir: `smoke: 14 passed (sections: static, run_lock)`, 61 s. `check-refs`: 321 references, 0 missing. `check-sizes`: 67 rows, 0 wrong. Raw: [run4.txt](attachments/4bccfe0f-c4c0-4c2e-b9c6-e0fd8a36e5ab/blob.txt).
