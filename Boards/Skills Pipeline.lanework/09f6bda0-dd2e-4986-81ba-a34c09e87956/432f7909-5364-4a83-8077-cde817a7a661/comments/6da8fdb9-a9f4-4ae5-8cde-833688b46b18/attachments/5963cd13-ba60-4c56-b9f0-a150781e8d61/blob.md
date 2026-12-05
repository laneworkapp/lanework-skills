# Review walk: smoke-scope at cc9910f9

- **Context**: card body, the whole thread (counsel `d72c047d`, plan `3eb0b558`, fail-before `8cd17e51`, sample `5d41fdcf`, built `c554c3dd`, both asks), repo `CLAUDE.md`. The linked card on shared smoke variables is relevant only as the full-run-only failure class the scoped rule accepts. No sibling duplicates this work.
- **Diff from the merge-base**: base `4d9ca48d`, three commits `371506fc`, `812a7962`, `cc9910f9`. `CLAUDE.md` +2/-1, `tests/scope.sh` +321 (new), `tests/smoke.sh` +173/-2. Read whole.
- **Correctness vs done-when**:
  - Lock: two runs one after the other, dead-holder take-over, reused pid, three waiters, killed waiter, uncreatable path: all in `run_lock`, reproduced green. Every counsel property is present (fixed `/tmp` path, override variable, no fd, tmp+rename, release only of own pid+start, `--list` and usage error take none). Gap: liveness compares a `TZ`-dependent string (blocking 2).
  - Scope: prints one line, `static` always in it, a `smoke.sh` hunk outside a section → `full`, a file with no row → `full`, map gaps → `full`. Gap: the map check does not follow files a script reads or a test helper runs (blocking 1).
  - Sample: 14 rows, 4 `full`, meets the worded bar. It cannot discriminate (note 1).
  - Timed full run alone: owed, as the counsel record allows.
- **Project conduct**: commits separate, plain messages; nothing under `skills/`; no CHANGELOG or docs entry, as ruled. The `CLAUDE.md` Verified line matches body ▸ Decided. No "assume Y" shapes.
- **Both paths**:
  - Lock: full and `--only` both take it (one call site after `start_run`). INT/TERM/HUP → `run_cleanup` → release; SIGKILL → stale lock → take-over as `gone`. Kill between the lock write and `LOCKED=1` → lock left with a dead pid → next run takes over. Fine.
  - Scope: section-text reads, script-to-script runs, smoke.sh hunks covered. Script-to-template reads and test-helper runs are not covered (blocking 1).
- **Fail-before**: FIXER RUN (`8cd17e51`): by hand, because the runner is the thing under test; the reasoning holds. My own concurrent merge-base run was denied by the permission classifier (two smoke runs at once); not worked around. REASONED: the merge-base runner has no lock, so two runs overlap.
- **Test adequacy**: `run_lock` is the last section and its row is the last in `SECTIONS`; scope cases sit in `static` beside the `--list`/`--only` runner cases. Named and located like the neighbours. The `static` scope case expectation for `script` is taken from the row under test (note 1).
- **Blast radius**: plan expected `tests/smoke.sh`, `tests/scope.sh`, repo `CLAUDE.md`; actual is the same three. No churn.
- **Population**: sample 14 branches, 4 `full`; new `ok` lines 35 in total across the 7 rows that added any, all inside a named section. The gap instances in blocking 1 come from 8 one-line commits on a throwaway clone; each omits at least one section on its reader's row (readers found by grep of `skills/*/scripts/*` for `templates/` and `references/` paths, plus `tests/import-case.py`): 8 of 8. Only the plan case was run to a red section; the others are row arithmetic.

**Raw, own runs**

- `skills/plan/templates/lanes.md`, `Working` → `In progress`, committed: `tests/scope.sh <branch> HEAD` → `static`. `SMOKE_LOCK=<mktemp>/lock tests/smoke.sh --only static,plan`: rc 1, 66 s; `ok 8 - scope.sh: ...` then `smoke: section plan`, `ok 9`..`ok 12`, `claim-ticket.sh: no Working lane on .../Sync: v2 Plan.lanework`, `smoke: failed in section plan`. Load 56 on 10 cores.
- One-line appends, `tests/scope.sh <branch> HEAD`: `skills/plan/templates/board.md` → `static`; `skills/discovery/templates/board.md` → `static,label_kinds`; `skills/discovery/templates/lanes.md` → `static,label_kinds`; `skills/lanework/templates/label-kinds.md` → `static,founding,label_kinds,lease,signature`; `skills/lanework/references/board-kinds.md` → `static,lane_actors,signature`; `skills/lanework/templates/design-loop-lanes.md` → `static,founding,lane_actors,signature`; `skills/import/scripts/trello-to-lanework-csv.py` → `static,usage_guard,signature`.
- `lock_op` text extracted from `tests/smoke.sh` at `cc9910f9`, a fake `tests/smoke.sh` holder (`sleep 30`): take under `TZ=America/Los_Angeles` → `started Sat Dec  5 09:03:24 2026`; waiter same zone → `held by pid <h> (sections: holder)`, rc 10; waiter `TZ=UTC` → `its holder, pid <h>, is a new process (pid reused): taken over`, rc 0, lock now `started Sat Dec  5 17:03:24 2026` with the waiter's pid.
- `--only run_lock` at `cc9910f9`, override lock: `smoke: 5 passed (sections: run_lock)`, 8.8 s.

**Hypotheses**, written after reading the card and the diff; the thread came in the same read as the card body, so the reports were seen first. 5 of 10 held.

1. Liveness check mismatch lets a waiter steal a live holder's lock. Held: `TZ` differs → "pid reused" → taken over (blocking 2).
2. A nested run under the machine lock deadlocks (a section running `release.sh` or `smoke.sh` on a real section). Refuted: `release_gate` stops at "not on main" before smoke; `static` uses `--list` and a usage error, which take no lock; `run_lock` overrides the path per run.
3. A killed waiter or interrupted holder leaves a lock that blocks. Refuted: no fd held; a dead pid is taken over; tmp+rename keeps the file whole; the INT/TERM/HUP traps reach the release.
4. A section subshell's exit releases the run's lock early. Refuted: subshells do not run the parent's EXIT trap, and release checks pid and start time.
5. A stopped or hung holder blocks every run indefinitely. Held, by design (counsel: no wait limit) → note 2.
6. Scope misses files a script reads rather than a section. Held (blocking 1, plan run).
7. Scope misses files a test helper runs. Held (`import-case.py` → `import`, blocking 1).
8. `smoke.sh` hunk edges (pure insertion, pure deletion, header line) are misattributed. Refuted, reasoned: `-U0` counts with 0 handled; the header line is outside `a < ln <= b` → `full`.
9. A deleted or renamed script drops out of scope. Refuted, reasoned: `--no-renames` gives both paths; a row matching no file is a map gap → `full`.
10. The done-when sample cannot tell a wrong map from a right one. Held → note 1.
