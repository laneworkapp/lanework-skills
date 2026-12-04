---
schema: 1
kind: card
title: "The item 9 watch smoke case waits a fixed 2 s, so a slow-starting watcher gives a false failure"
order: 9216
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T09:04:33Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T09:04:33Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The smoke case for the watch's edited-sheet rule waits a fixed two seconds for the watcher instead of proving it is live, so a slow start gives a false failure.

## What is wrong

In `tests/smoke.sh`, the case under the comment "events.md item 9: an edit to the board sheet, a lane body or the guide prints one CHANGED line" starts `watch-boards.sh` on a scratch board and then runs `sleep 2` before it appends to `index.md`, `lane/index.md` and `CLAUDE.md` in turn. The `--skills` cases in the same section do not wait blind. Their `probe()` helper (described there as retried, because fswatch may still be starting) writes a probe file and waits for its `CHANGED` line until the watcher has shown it is live.

If fswatch is still starting when the first append lands, that append fires no event, `wait_for` times out after ten seconds, and the run goes red with "item 9: an edit to index.md was not reported". Nothing is wrong with the rule or the watcher; the test only lost a race. It did not happen in three runs at load averages of 9 to 12, so it will show up as an occasional red run on a busy machine.

## Proposal

Replace the `sleep 2` with a probe: before the loop, write a probe `.md` into the scratch board and wait for its `CHANGED` line, retrying as `probe()` does, then run the three edits. Use or share the existing helper rather than writing a second one.

## Files

- `tests/smoke.sh`: the item 9 case at the end of `sec_watch`, and the `probe()` helper above it.

## Verification

Run the watch section under load, and once with the watcher's startup delayed by a few seconds (a wrapper that sleeps before exec). The case must still pass, and must still fail when the watcher stops printing a lane body.

## Done when

- The case has no fixed wait for the watcher to come up.
- It passes with a slow-starting watcher and still goes red on a mutant watcher that drops lane-body lines.

## Risks

- A probe file adds one more `CHANGED` line to the log. The exactly-once counts are per path, so they are not affected.

## Source

A note from the review of [Watch has no rule for an edited lane body, board sheet or guide](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463).
