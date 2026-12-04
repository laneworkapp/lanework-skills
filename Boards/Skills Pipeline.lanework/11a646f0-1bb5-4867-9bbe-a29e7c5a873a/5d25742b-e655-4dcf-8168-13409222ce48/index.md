---
schema: 1
kind: card
title: "The commit-board live-lock smoke case waits a fixed 2 s and failed once under load"
order: 2048
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The `commit_board` smoke case for a live lock waits a fixed 2 s for the second run to report the lock, so a loaded machine gives a false failure.

## What is wrong

In `tests/smoke.sh`, section `commit_board`, the lock case starts a second `commit-board.sh` in the background while a live pid holds the lock, sleeps 2 s, then requires that HEAD has not moved and that the waiter's output already names the holding pid. In one full smoke run with the six groups in parallel the case stopped at `commit-board did not wait on a live lock:` with an empty output file: the waiter had not printed its wait line yet. The same head passed the whole group alone right after (68 passed). The change under test touched nothing in `commit-board.sh` or the case. Seen once; the cause is reasoned from the case text, not reproduced.

## Proposal

Replace the fixed sleep with a bounded poll: wait up to about 20 s for the holding pid to appear in the waiter's output, then check HEAD. Keep the failure message, and print the elapsed time with it.

## Files

- `tests/smoke.sh`: the live-lock case in `sec_commit_board`.

## Verification

`--only commit_board` run twenty times in a row under load (another smoke group running beside it), all green. A mutant `commit-board.sh` that ignores the lock still fails the case.

## Done when

- The case has no fixed sleep before its first assertion.
- Twenty loaded runs pass, and the mutant fails.

## Risks

- A poll that only looks at the output could pass a script that prints the wait line and then commits anyway: keep the HEAD check after the poll.

## Source

Seen in the full smoke run that gated [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d).
