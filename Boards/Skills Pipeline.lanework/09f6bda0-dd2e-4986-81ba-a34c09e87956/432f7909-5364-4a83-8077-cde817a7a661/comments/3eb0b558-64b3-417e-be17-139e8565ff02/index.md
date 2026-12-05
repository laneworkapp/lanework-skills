---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:40:54Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:40:54Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Plan: the three commits the counsel record names, on `smoke-scope`.**

- **Commit 1, lock**: a run lock file at one fixed `/tmp` path (`SMOKE_LOCK` overrides), taken by every run that runs a section after the pid line. Holder = pid, its start time and its sections. Every read and write of the lock goes through one `python3` call holding `flock` on a guard file for milliseconds: no child inherits it, and take-over of a dead holder, the take and the release are one step each. Alive = pid alive, same start time, command names `smoke.sh`. Unreadable lock → wait, never taken over. Release from the exit trap, only a lock whose pid and start are this run's. New section `run_lock` at the end of `SECTIONS`, nested runs of a cheap section under an override lock in the scratch dir.
- **Commit 2, scope**: `tests/scope.sh <base>` and `--check [<file>]`, the map as rows inside `scope.sh`. Section spans from the top-level function list `bash` itself reports; a `smoke.sh` hunk outside one section → `full`. One `static` case: the map check passes, and a copy with one section dropped from a row fails naming it.
- **Commit 3**: repo `CLAUDE.md`, the Verified line and the batching line.
- **Runs**: `bash -n`, then `--only static,run_lock`, one at a time. FAIL-BEFORE: the first lock case's commands by hand against the merge-base runner.
