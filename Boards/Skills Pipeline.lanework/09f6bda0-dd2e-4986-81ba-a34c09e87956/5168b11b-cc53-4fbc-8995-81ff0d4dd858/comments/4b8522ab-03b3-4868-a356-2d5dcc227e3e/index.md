---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:06:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T02:06:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build this now, ahead of the Approved queue, as the body's proposal stands; every other branch takes `main` in before its next run**

- **Approach**: the three steps of the body, unchanged. Two deliveries on top:
  - the new case sits right after the `svcheck` and `svrefused` definitions, before the first stamp-value loop. Both red runs then stop in the section's first minute, not after the loops.
  - the 10-minute line cannot be shown at load 76 on 10 cores. The change merges on the correctness evidence; the card stays in Active until one `--only static,braces` run with the load below 10 is on the thread.
- **Not**:
  - waiting for a quiet machine before the merge: the queue is what keeps it loaded, and 46 `tests/scope.sh` rows name `braces`, so nearly every queued run pays the old cost
  - a private `SMOKE_LOCK` to skip the queue: the machine lock holds for this card too
  - a rebase under a live or queued run: the run would read scripts that changed under it
- **Split and order**: one fixer, one commit. No branch in flight has a hunk inside `sec_braces`: [per branch](attachments/a1883157-ce87-4957-b649-725cfd0e0ac2/blob.txt). After the merge, each branch, before its next run: commit what is uncommitted, stop its own waiting run, rebase onto `main`, start the run again. No conflict is expected, and `tests/scope.sh main` prints the same list after the rebase. A run that already holds the lock finishes as it is. No new run that selects `braces` starts on another branch until this is merged: the lock has no queue order. [The not-UTF-8 name, model and session card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) starts after this merge.
- **Tier**: sonnet
- **Review**: standard. The reviewer reads the hunk list (all inside `sec_braces`) and both red runs.
- **Verify**: as the body. Three runs, one at a time, each behind the lock: red with a constant `bsnap`, red with the guard out, then green with a clock time on each `ok` line and `uptime` before and after. Under this load the green run is compared case by case with the timed run's seconds, not with the 10-minute line.
- **Open calls**: none
- **Back if**:
  - the guard trips in the green run: the script pair named
  - cases 130, 132, 133 and 134 together still take over half their timed seconds at a like load
  - a hunk lands outside `sec_braces`, or an existing `ok` line changes
  - a branch's rebase conflicts in `tests/smoke.sh`
  - the quiet run takes over 10 minutes
