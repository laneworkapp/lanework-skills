---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:33:45Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T16:33:45Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build now on its own branch, land last after the fix branches merge; one landing, whose full run is also the run timed alone**

- **Approach**:
  - **Parallel build.** The fix branches change `tests/smoke.sh` only inside sections and at one shared helper line. This card changes the runner tail, the usage header, one case in `static`, one new section and a new file. No overlap read in seven branch diffs. Rebase onto `main` once they are merged, then land.
  - **Lock: every run that runs a section, full or `--only`.** Load comes from the count of runs, and the timing-sensitive sections (`lease`, `watch`, `start_card`) are what a scoped run runs. `--list` and a usage error take no lock.
  - **Lock form**: as body ▸ Risks has it, a holder pid and takeover of a dead holder. Path: one fixed path under `/tmp`, never under `TMPDIR` (sessions on this machine run with different `TMPDIR` values, so a `TMPDIR` lock would not be shared). One environment variable overrides the path; the lock cases use it and never touch the machine lock.
  - **Lock properties owed**: a holder is alive only when the pid is alive and is a smoke run (pid reuse); a lock just taken, holder not yet written, is never taken over; several waiters on a dead holder's lock, one proceeds at a time; a waiter prints its own pid line, then the holder's pid and sections, and a kill of the waiter leaves the lock as it was; a run releases only a lock it holds, from its exit trap; a lock path that cannot be created exits non-zero naming the path, never an unlocked run.
  - **`tests/scope.sh <base>`**: prints one line, `full` or a section list that goes to `--only` as printed. Reads committed changes from the merge-base; a dirty tree is named on stderr. `static` is in every list. A `tests/smoke.sh` hunk inside one `sec_<name>` function → that section; any line outside a section function (helpers, fixtures, runner, `SECTIONS`) → `full`. Files under `tests/` have rows too (`merge-case.sh`, `import-case.py`, `fixtures/`, the two check scripts).
  - **The map is checked, not asserted.** Besides the no-row case the body names: a `static` case fails when a section's text runs or reads a file under `skills/` whose row lacks that section, and a script's row carries the sections of every script that runs it (`start-card.sh` runs `post-comment.sh` and `move-card.sh`).
  - **Runs while building**: `bash -n`, then `--only static,<the new section>`. No full run before landing: the machine load average stood near 260 on 10 cores when this was written.
- **Not**:
  - `lockf(1)` or a held file descriptor: stand-ins and lease timers inherit it, so an orphan left by a killed run would hold the lock for up to an hour. It also puts a wrapper pid in front of the run's pid line.
  - A lock for full runs only: several scoped runs overlapping is the seen failure at a smaller size.
  - A map derived at run time with no table: the body's Risks line is written against rows.
  - A full run on a loaded machine offered as the timed figure, or a CI duration offered in its place.
  - Landing part 1 by itself: it costs one more full run, and the fix batch does not wait on it.
  - A `CHANGELOG.md` entry or a `docs/` page: nothing a plugin user sees changes.
- **Split and order**: one fixer, one branch, three commits in the body's order (lock and its section; `scope.sh`, the map and its `static` cases; the two repo `CLAUDE.md` lines, wording from body ▸ Decided, part 4 as one line). One landing, after the fix branches. The `smoke.yml` open call below gates only a fourth commit, not these three.
- **Tier**: opus
- **Review**: adversarial (concurrency in the diff; the fixer runs at opus)
- **Verify**:
  - Lock section, real runner, override lock under the scratch dir, nested runs on a cheap section that does not hold the lock cases: two runs started together, the second's first section line comes after the first's last line, and its wait line names the first's pid. A lock left by a dead pid is taken over. A lock held by a live pid that is no smoke run is taken over. Three waiters on a dead lock never overlap. The first of these fails against the runner at the merge-base.
  - Scope: a table on the thread, at least eight past branches by base and tip sha, today's fix branches among them, at least four for which `scope.sh` prints a list and not `full`. Per row: the printed line, the count of new `ok` lines, and whether each sits in a named section. Beside it, how many of the sample went `full`. Read from the diffs: three of today's seven go `full` (two change `lib.sh`, one a shared helper line).
  - Map: drop one section from a script's row → the `static` case fails naming it. Quote that run.
  - **Timed alone**: after the rebase, one full run under `time`. Alone = it holds the machine lock, no build worker or other smoke run is alive, and the one-minute load average is below the core count at the start. Quote `uptime` before and after, the sha, the real time and the `smoke: <n> passed` line. This run is also the card's own gate (its change to `tests/smoke.sh` is outside one section). Machine not quiet → the card stays in Active with the other evidence posted and this line named as owed.
  - **Measured for reference, not the figure owed**: the hosted macOS runner took 64 to 119 minutes a run over the 12 latest completed runs (2026-12-05), each on a machine of its own.
- **Open calls**: `.github/workflows/smoke.yml` is not under body ▸ Touches. Measured 2026-12-05: every push starts a full run, a push that changes only `Boards/` included; 20 runs were queued or running; a run waited up to 1 h 40 min for a runner and finished up to 3.5 hours after its push; 29 of the 180 completed runs since 2026-12-01 are red, all on `main`. The scoped rule leans on that run. Options: **A**, the workflow skips a push that changes only `Boards/`, and a newer push to a branch cancels that branch's older run; **B**, leave the workflow, the full run on `main` stays hours behind. Recommended: A.
- **Back if**:
  - the map check cannot be made mechanical for a section (paths built from variables the check cannot follow)
  - more than half of the scope sample prints `full`
  - a fix branch, once merged, adds a section, a script or a change to the runner tail
  - the lock needs a wait limit or a way to skip it to get a case green
  - the machine is not quiet within a day of the fix branches merging
  - the full run at landing fails in a section this card did not touch
