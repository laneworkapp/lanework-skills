---
schema: 1
kind: card
title: "The stderr notes in move-card and label-card land on stdout when stderr is a broken pipe"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The three stderr notes in `move-card.sh` and `label-card.sh` land on stdout when stderr is a pipe whose reader has already gone, so a caller that reads stdout as the card path gets two lines.

## What is wrong

Each note is written as `( trap '' PIPE; echo "..." >&2 ) || true`. That keeps a closed stderr (`2>&-`) from changing the exit code. It does not cover a broken pipe: `/bin/bash` 3.2 keeps the failed `echo` in its output buffer, and when the subshell exits it flushes that buffer to stdout. Measured at `0af43fb3`: `move-card.sh <board> <card> Shaping --model m >out 2> >(exec true)` exits 0 and moves the card, but `out` holds the note before the new path. `label-card.sh` does the same. A bare `bash -c` with the same construct shows it, and a direct run of the unstaked form confirms the same leak.

The construct appears in three places under `skills/`: the unstaked note and the retired-key note in `skills/work/scripts/move-card.sh`, and the retired-key note in `skills/work/scripts/label-card.sh`. No other script carries it.

## Proposal

Redirect inside the subshell: `( trap '' PIPE; exec 1>&2 || exit 0; echo "..." ) || true`. Measured on `/bin/bash`, stdout holds only the path in all three states: broken pipe, `2>&-`, and open stderr (note on stderr). Keep the `|| exit 0`: the same form without it prints the note to stdout under `2>&-`.

## Files

- `skills/work/scripts/move-card.sh`: the unstaked note and the retired-key note.
- `skills/work/scripts/label-card.sh`: the retired-key note.
- `tests/smoke.sh`: cases for the broken pipe.

## Verification

Run each note path with `2> >(exec true)` and with `2>&-`. Stdout is the path only, the exit is 0, the write landed.

## Done when

- A broken stderr pipe leaves stdout as the path alone, on all three notes.
- The existing closed-stderr case in `board_writes` still passes.

## Risks

- The existing case tests only `2>&-`, so it passes with either form. The new case must use the pipe.

## Source

A note from the review of [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d).
