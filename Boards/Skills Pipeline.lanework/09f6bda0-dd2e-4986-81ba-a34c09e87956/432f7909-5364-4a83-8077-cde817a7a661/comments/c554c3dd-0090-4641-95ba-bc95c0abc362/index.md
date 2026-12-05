---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:58:23Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:58:23Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Built: three commits on `smoke-scope`, rebased onto `main` at `4d9ca48d`; scoped run green.**

- **Commits**: `371506fc` run lock and section `run_lock`; `812a7962` `tests/scope.sh`, its map and two `static` cases; `cc9910f9` repo `CLAUDE.md` Verified line and the batching line.
- **Run**: `tests/smoke.sh --only static,run_lock` at `cc9910f9`: `smoke: 13 passed (sections: static, run_lock)`, 35 s, load 39 on 10 cores. Raw: [run3.txt](attachments/ceda022c-dc47-4c6b-8cb1-83481fdd3d67/blob.txt).
- **Lock cases** (5, `run_lock`): two runs together one after the other, the second's wait line naming the first's pid after its own pid line; take-over of a sleep holder and of a reused pid; three runs on a dead lock, one take-over, no overlap; a killed waiter leaves a held or an unreadable lock as it was; `--list` and a usage error take none; an uncreatable path stops the run naming it.
- **`tests/scope.sh` on this branch**: `full` (the runner tail is outside every section), so the card's own gate is the full run.
- **Owed**: the timed full run, alone, after the fix branches merge. `.github/workflows/smoke.yml` untouched (open call).
