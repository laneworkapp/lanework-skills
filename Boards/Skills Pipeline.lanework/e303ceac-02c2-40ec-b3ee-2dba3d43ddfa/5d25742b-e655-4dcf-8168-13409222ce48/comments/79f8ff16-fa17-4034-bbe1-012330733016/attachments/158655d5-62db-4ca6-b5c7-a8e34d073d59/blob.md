- **Context**: card body, counsel record, shaping, plan, fail-before and loaded-runs records read whole. The linked source card was not opened; the body's citation of it is background only.

- **Diff from the merge-base**: base `035134f2`, head `8e376379`, one file, `tests/smoke.sh`, +8 -4, one commit.

- **Correctness vs done-when**:
    - No fixed sleep before the poll: holds. `waitfor` polls `held by pid $HP (` with `grep -F`. That fragment matches the script's own wait line, `waiting on the lock held by pid ${pid:-?} ($LOCK)`, at `commit-board.sh:143`.
    - The settle after the poll stays: `sleep 1`, then HEAD unmoved, `kill -0 $WP`, and no `^exit ` line.
    - `waitfor` is defined once, in the prelude; the copy in `sec_lease` is gone.
    - Holder `sleep 60` is above the 20 s bound plus the 1 s settle.
    - On failure, `cbw_fail` kills both pids and prints the reason, the elapsed seconds and the output.

- **Project conduct**: test-only change. Nothing under `skills/` or `docs/`, so no docs or README page is owed. One commit with a plain message. No board writes on the branch.

- **Both paths**: the dead-pid reclaim case after it is unchanged and still runs. The live path now has two waits with separate jobs.

- **Fail-before**: FIXER RUN checked (the 3 s late start is red on the unchanged case and green on the new one). An own run of mutant B is in Checked.

- **Test adequacy**: inline in the case, in the style of its neighbours. `cbw_fail` is local to the section. `t0` is reused in the section later, but each use assigns it first.

- **Blast radius**: as expected, one case plus moving a helper. `waitfor` has the same text in the prelude, and the fixer records the same lease count, 65.

- **Population**: the fixer records 20 of 20 runs and both counts (35 and 65), each with its denominator.

**Hypotheses**, written before reading the fixer's reports. 1 of 5 held.

1. The poll matches a pid prefix, so a holder of 123 passes on a line naming pid 1234. Refuted: the trailing ` (` anchors the pid.
2. `waitfor` is not visible to `sec_commit_board`, or its `eval` breaks under `set -u`. Refuted: it is defined in the prelude, and `$HP` and `$T` are both set when it runs.
3. The check that the waiter is still running is weak. Held, as a note: `kill -0` succeeds on a waiter that has exited but not been reaped (a zombie). The `^exit ` grep covers this, because the subshell writes that line before it exits, so it is redundant rather than wrong.
4. A 1 s settle misses mutant B under load. Refuted on this machine: own runs of mutant B in a throwaway copy failed at the settle check 3 of 3 (`it went on past the wait line, after 1 s`), output ending in the commit and `exit 0`. Under heavy load the margin can still run out; the card accepts that risk.
5. Moving `waitfor` changes `sec_lease`. Refuted: the text is identical and the lease count is the same.
