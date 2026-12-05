---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:29:23Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:29:23Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: poll for the wait line, then hold a short settle before the HEAD check, and prove it with two mutants**

- **Approach**: Two waits with two jobs. First, a wall-time-bounded poll (about 20 s) for the waiter's wait line. Then a short fixed settle (about 1 s), and only then the negative checks: HEAD unmoved, the waiter still running, no `exit` line in its output. The old 2 s sleep did both jobs at once. A poll alone leaves no window in which a wrong commit could land, so the HEAD check would pass a script that prints the line and commits a moment later. A fixed settle before a negative check cannot give a false failure: load only lengthens it.
- **Not**:
  - Not a bare poll followed at once by the HEAD check: that is the hole the body's Risks section names, left open.
  - Not a longer fixed sleep: the same flake, moved.
  - Not a bare grep for the pid: match it in the wait line's own words (`held by pid <pid>`), so a digit run in a scratch path cannot pass the poll.
  - Not a third poll idiom: `tests/smoke.sh` already has `waitfor` (wall-time bound, 0.1 s step) beside the lease helpers. Use it. If the section cannot see it under `--only commit_board`, move it to the prelude, never copy it.
  - Not the other fixed sleeps in `tests/smoke.sh`: out of scope here.
- **Split and order**: one worker, one file. The body first: Proposal gains the settle and the phrase match, Verification gains the second mutant, Done-when reads "no fixed sleep before the poll's assertion; the settle after it stays".
- **Tier**: sonnet
- **Review**: standard. Test-only, one case, no trigger for adversarial.
- **Verify**:
  - Mutant A, `commit-board.sh` ignores the lock: the case fails at the poll, with the elapsed time printed.
  - Mutant B, prints the wait line and commits without waiting: the case fails at the HEAD check. This is the mutant a bare poll would pass.
  - Mutants live in a scratch copy, never in a commit.
  - Twenty runs of `--only commit_board` beside another running group: all green.
  - The holder's lifetime (`sleep 30` today) stays well above poll bound plus settle, or a slow run lets the holder die and the waiter commit, which reads as a false failure. Raise it; the case kills it anyway.
  - On failure the holder and the waiter are both killed, as today.
- **Open calls**: none
- **Back if**:
  - The flake reproduces with the wait line present in the output: the cause is then not the fixed wait, and the proposal is wrong.
  - Mutant B cannot be made to fail without a settle longer than about 3 s.
  - Moving `waitfor` changes any other section's output.
