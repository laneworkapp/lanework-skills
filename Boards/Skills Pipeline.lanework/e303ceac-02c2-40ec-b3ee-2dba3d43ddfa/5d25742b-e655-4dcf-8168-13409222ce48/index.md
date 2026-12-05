---
schema: 1
kind: card
title: "The commit-board live-lock smoke case waits a fixed 2 s and failed once under load"
order: 193536
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T18:17:15Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The `commit_board` smoke case for a live lock waits for the second run to say it is waiting instead of sleeping a fixed 2 s, so a loaded machine no longer gives a false failure.

## What is wrong

In `tests/smoke.sh`, section `sec_commit_board`, the live-lock case starts a second `commit-board.sh` in the background while a live pid holds the lock, runs `sleep 2`, then requires at once that HEAD has not moved and that the waiter's output names the holding pid. The one sleep does two jobs: it gives the waiter time to start, and it leaves time for a wrong commit to show. When the waiter takes more than 2 s to print its line, the case stops at `commit-board did not wait on a live lock:` although nothing is wrong.

Seen once, in a full run with six groups in parallel: the output file was empty, and the same head passed the group alone right after (68 passed, inherited from the filing).

Repro on a throwaway repo (measured): run the case's own lines with the second `commit-board.sh` started after a 3 s delay. The check fails while HEAD has not moved. With no delay it passes. To repeat it, hold the lock with a live `sleep`, start `( sleep 3; commit-board.sh ... ) &`, and run the case's `sleep 2` check.

## Proposal

Two waits with two jobs, in the live-lock case only:

1. Poll for the wait line, bounded by wall time at about 20 s, with the suite's `waitfor`. Match the line's own words and this holder, `held by pid <holder pid> (`, with `grep -F`, so a digit run in a scratch path cannot pass.
2. Then a short fixed settle of about 1 s, and only then the negative checks: HEAD unmoved, the waiter still running, no `exit` line in its output. A fixed settle before a negative check cannot fail falsely, since load only lengthens it.

- The failure message prints the elapsed time and the output. The holder and the waiter are both killed on failure, as today.
- The holder's `sleep 30` rises (60 s or more), well above the poll bound plus the settle, so a slow run cannot let the holder die and the waiter commit.
- `waitfor` is defined inside `sec_lease`, and every section runs in its own subshell, so `sec_commit_board` cannot see it. Move it to the prelude beside the other shared helpers. Do not copy it.

Routes rejected: a bare poll followed at once by the HEAD check passes a script that prints the line and commits a moment later (measured below). A longer fixed sleep is the same flake, moved. The other fixed sleeps in `tests/smoke.sh` are out of scope.

## Files

- `tests/smoke.sh`: the live-lock case in `sec_commit_board`; `waitfor` and its comment move from `sec_lease` to the prelude.

No file under `skills/` or `docs/` changes.

## Verification

- Fail-before: the unchanged case with the waiter started after a 3 s delay fails. Pass-after: the new case with the same delay passes. The delay lives in a scratch copy only.
- Mutant A, `commit-board.sh` ignores the lock: the case fails at the poll, with the elapsed time printed.
- Mutant B, `commit-board.sh` prints the wait line and then commits without waiting: the case fails at the HEAD check. In a scratch copy, one way is `rm -rf "$LOCK"; continue` right after the line that prints the wait message in `take_lock`. A mutant that only leaves the loop stops at the lock-ownership check and proves nothing.
- Both mutants live in a scratch copy, never in a commit.
- `tests/smoke.sh --only commit_board` twenty times in a row with another smoke group running beside it, all green. `--only lease` and the full run pass after the move of `waitfor`.

Measured during shaping, with the case's lines on a throwaway repo and not through `tests/smoke.sh`: mutant A failed at the poll after 21 s; mutant B passed a bare poll 3 of 3 times and failed with a 1 s settle 3 of 3 times.

## Done when

- The case has no fixed sleep before the poll; the settle after the poll stays.
- `waitfor` is defined once, in the prelude.
- Both mutants fail the case, at the places named above.
- Twenty loaded runs pass.

## Risks

- Under heavy load mutant B could commit later than the settle, and the case would miss it. The real script is never failed by this. If B cannot be made to fail with a settle of about 3 s or less, go back to shaping.
- If the flake shows up with the wait line already in the output, the fixed wait is not the cause and this proposal is wrong.

## Recommendation

Build: a one-file test change that removes a seen flake and makes the case catch a mutant a plain poll would pass.

## Source

Seen in the full smoke run that gated [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d).
