---
schema: 1
kind: card
title: "The watch smoke failure prints the wrong attempt's log and a count it did not measure"
order: 1024
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T04:25:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T04:25:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The watch smoke case's new failure branch prints the wrong attempt's log and states a count it did not measure.

## What is wrong

In `tests/smoke.sh`, the two-write case in `sec_watch` (about line 2796) fails when a same-second attempt showed one `CHANGED` line and no later attempt landed in one second to confirm or clear it. Two things in that failure output are wrong.

- It runs `cat "$WT"`, and `$WT` is rewritten by every attempt. The log shown belongs to the last attempt, which by construction crossed a second, not to the attempt that folded. A forced sequence of fold, cross, cross printed attempt 3's log.
- The text says "1 CHANGED line" always. The branch is reached whenever an attempt folded (`tw_fold` above zero), and the folding attempt's count (`tw_n`) can be 0, for example when the watcher died and printed nothing. The message then claims a count that was never seen.

The pass and skip outcomes are right. Only the diagnosis a failing run prints is off, so whoever reads a red run is pointed at the wrong evidence.

## Proposal

- When an attempt folds (`tw_n` is not 2 and the writes landed in one second), copy `$WT` aside, for example to `$WT.fold`, replacing any earlier copy.
- The failure branch prints that copy, not `$WT`, and prints `$tw_n` (saved with it) in place of the fixed "1".

## Files

- `tests/smoke.sh`: the fold bookkeeping and the failure branch at the end of the two-write case in `sec_watch`.

## Verification

Run the case with the watcher and `stat` stubbed so the attempts go fold, cross, cross, then fold with 0 lines. The failure output must show the folding attempt's log and its real count in both runs.

## Done when

- A failing run prints the folding attempt's log and the count that attempt measured.
- The pass and skip outcomes of the case are unchanged.

## Risks

- The case depends on timing, so it can only be forced with stubs. Keep the stubs out of the committed test, or make them an environment switch the case already tolerates.

## Source

A note from the review of [The watch misses a second edit made in the same second with the same size](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6899ba87-e8c0-474c-be26-f0cb22ddb287).
