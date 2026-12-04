---
schema: 1
kind: card
title: "The watch smoke failure prints the wrong attempt's log and a count it did not measure"
order: 164864
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T04:25:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The two-write watch smoke case's failure branch prints the log of the attempt that folded and the count that attempt measured.

## What is wrong

In `tests/smoke.sh`, the two-write case in `sec_watch` runs up to three attempts and counts the `CHANGED` lines for one card path in `$WT`. Its second failure branch (the `elif` after the loop) is reached when an attempt put both writes in one second and showed a count other than 2 (`tw_fold` above zero), and no later attempt landed in one second to confirm or clear it. Two things in what it prints are wrong.

- It runs `cat "$WT"`. Every attempt starts the watcher with `> "$WT"`, so the log shown is the last attempt's, which by construction crossed a second, not the attempt that folded.
- The text says "showed 1 CHANGED line" always. The folding attempt's count (`tw_n`) can be 0, for example when the watcher died and printed nothing. The message then claims a count that was never seen.

Measured: a copy of the loop's bookkeeping with the attempts forced to fold with 0 lines, cross, cross ends with `tw_fold=1` and `tw_n=0`, so the branch prints "1" for a measured 0. The count variable still holds the folding attempt's value there, because the crossed attempts `continue` before `tw_n` is set again; the fix should not lean on that order.

Claim checked against main: the card named the case "about line 2796". It sits at about line 2870 now, so the line number is dropped. The first failure branch (a fold on both tries) prints the last attempt's log and says "on the last", which is right; it stays.

The pass and skip outcomes are right. Only the diagnosis of a failing run is off.

## Proposal

- When an attempt folds, copy `$WT` to `$WT.fold` (replacing an earlier copy) and set `tw_fn=$tw_n` beside it, in the same step that increments `tw_fold`.
- The `elif` branch prints `$tw_fn` in place of the fixed "1" ("showed $tw_fn CHANGED lines, not 2") and runs `cat "$WT.fold"`.
- Nothing else in the case changes.

This change belongs with [The item 9 watch smoke case waits a fixed 2 s, so a slow-starting watcher gives a false failure](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/119ea0fe-cd11-4d7d-b79e-9514adaced2f), one fixer in one pass: both edit `sec_watch` in `tests/smoke.sh`, both are test-only, and one `--only watch` run verifies both.

## Files

- `tests/smoke.sh`: the fold bookkeeping and the `elif` failure branch at the end of the two-write case in `sec_watch`.

## Verification

Section `watch`, on a scratch copy of `tests/`, `skills/` and the pipeline board's `.schema/` under `mktemp -d`, with two stubs there and nowhere else.

- A `watch-boards.sh` that execs the real one except when its state-file argument starts `snap-twice-`; for those it prints one line `stub attempt N` (N from a counter file) and then a scripted number of `CHANGED` lines for the card path, then exits.
- A `stat` shim first on PATH that returns scripted pairs for `stat -f %m` on the card path (equal pair = same second, unequal = crossed) and passes every other call to the real `stat`.
- Fail-before and pass-after on the sequences fold with 0 lines, cross, cross, and fold with 1 line, cross, cross. Before: the output ends with attempt 3's log and "1 CHANGED line". After: it shows `stub attempt 1` and the real count (0, then 1).
- Unchanged outcomes: fold then a same-second attempt with 2 lines passes; all attempts crossing prints the skip line; two folds still print the "failed on both tries" message with the last log.

## Done when

- A failing run prints the folding attempt's log and the count that attempt measured.
- The pass, the skip and the fail-on-both-tries outcomes print what they print today.

## Risks

- The case depends on timing, so it can only be forced with stubs. They live in the scratch copy for the check and are never committed, which keeps the committed case free of test switches.
- The `.fold` copy is written only when an attempt folds, and the branch that reads it is reached only then, so it can never read a missing file.

## Recommendation

Fold into [The item 9 watch smoke case waits a fixed 2 s, so a slow-starting watcher gives a false failure](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/119ea0fe-cd11-4d7d-b79e-9514adaced2f): same function in the same file, test-only, verified by one `--only watch` run, so one fixer should take both.

## Source

A note from the review of [The watch misses a second edit made in the same second with the same size](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6899ba87-e8c0-474c-be26-f0cb22ddb287).
