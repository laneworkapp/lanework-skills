---
schema: 1
kind: card
title: "The item 9 watch smoke case waits a fixed 2 s, so a slow-starting watcher gives a false failure"
order: 163840
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T09:04:33Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The item 9 watch smoke case proves the watcher is live before it edits anything, so a slow-starting fswatch no longer gives a false red.

## What is wrong

In `tests/smoke.sh`, the case under the comment "events.md item 9: an edit to the board sheet, a lane body or the guide prints one CHANGED line" in `sec_watch` starts `watch-boards.sh` on a scratch board and then runs a fixed `sleep 2` before it appends to `index.md`, `lane/index.md` and `CLAUDE.md` in turn. The `--skills` cases above it do not wait blind: their `probe()` helper writes a new `.md` file and waits for its `CHANGED` line, retrying, until the watcher has shown it is live.

`watch-boards.sh` takes its baseline snapshot first and starts fswatch after. An append that lands in between fires no event, and nothing else fires one, so `wait_for` times out after ten seconds and the case prints "item 9: an edit to index.md was not reported". The rule and the watcher are fine; the test lost a race. It stayed green in three runs at load averages of 9 to 12, so it will show as an occasional red run on a busy machine.

Repro, forcing the slow start: put a `fswatch` shim first on PATH in a directory made with `mktemp -d`, one that runs `sleep 4` and then execs the real fswatch only when its arguments name `Item9.lanework`. Run `tests/smoke.sh --only watch`. The item 9 case goes red on its first edit.

Claim checked against main: the card asked to "use or share the existing helper". It cannot be shared as written. `probe()` hard-codes the `$PB` board, the `$W2` log and the `Probe.lanework/` name in its pattern, so it needs parameters first.

## Proposal

- Give `probe()` optional arguments, the board folder and the log, defaulting to `$PB` and `$W2`. The pattern takes the board's folder name from the folder, not from the fixed text `Probe.lanework`. Every existing call stays as it is.
- In the item 9 case, replace `sleep 2` with `probe "$I9" "$W9"`. The probe writes a `probe-N.md` at the board root, which is a file the watcher reports. Probing before the first edit also leaves no earlier write pending, so the later edits meet a live watcher.
- Leave the `sleep 1` before each exactly-once count. It waits for a duplicate, not for the watcher to start.
- The exactly-once counts are per path, so the probe's own `CHANGED` lines do not disturb them.

This card carries the change from [The watch smoke failure prints the wrong attempt's log and a count it did not measure](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c4f7e824-f3c8-40bb-9b27-a85c10f55e91) as well: that card edits the two-write case in the same function, a hundred lines above, and one fixer should do both in one smoke run. Its body is the spec for that part.

## Files

- `tests/smoke.sh`: `probe()` in `sec_watch` (two optional arguments, a folder-derived pattern), and the item 9 case at the end of `sec_watch` (`sleep 2` becomes one `probe` call). Also the two-write case, as the folded card says.

## Verification

Section `watch`, run as `tests/smoke.sh --only watch` on a scratch copy of `tests/`, `skills/` and the pipeline board's `.schema/` under `mktemp -d`.

- Fail-before: with the delaying fswatch shim from the repro, the item 9 case is red on main.
- Pass-after: the same run with the fix passes; it costs about ten more seconds, because the first probe is written before fswatch is live and is lost.
- Still sensitive: in the scratch copy, make `watch-boards.sh` drop lines for `lane/index.md` (a `grep -v` on its output). The case goes red at "an edit to lane/index.md was not reported".
- The `--skills` cases and the other watch cases pass unchanged.

## Done when

- The item 9 case has no fixed wait for the watcher to come up.
- It passes with fswatch delayed by four seconds, and goes red when the watcher drops lane-body lines.
- Every other `probe` call behaves as before.
- The folded card's two Done-when lines hold too.

## Risks

- A failing `probe()` exits without stopping the watcher, as it does today. The section runs in its own subshell; the watcher is left for the runner's cleanup, as for the existing cases.
- The shim and the mutant run only in the scratch copy. Nothing from them is committed.

## Recommendation

Build, with the folded card in one pass: a helper that already exists, given two arguments, replaces a blind sleep.
