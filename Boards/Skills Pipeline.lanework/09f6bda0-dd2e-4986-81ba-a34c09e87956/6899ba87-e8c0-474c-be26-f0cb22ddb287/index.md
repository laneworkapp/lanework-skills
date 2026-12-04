---
schema: 1
kind: card
title: "The watch misses a second edit made in the same second with the same size"
order: 10240
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T01:00:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:30:03Z
---
This card makes the watcher's snapshot use sub-second modification times, so a second same-size write inside one second is reported.

## What is wrong

The snapshot in `skills/watch/scripts/watch-boards.sh` is `stat -f '%m %z %N'`: whole-second mtime and size. When fswatch fires after a first write and a second write of the same size lands later in the same second, the next snapshot matches the last one, so `comm -3` sees nothing and the second write is never reported. The header says the diff sees every path that changed.

Repro on a throwaway board under a short-lived watcher: a card at `order: 1024`, set `order: 1111` just after a second boundary, wait 0.62 seconds, set `order: 2222`. Three runs printed 6 `CHANGED` lines where 9 writes were made: the second write was missed every run.

## Proposal

- Snapshot format `%Fm %z %N`: BSD `stat`'s `F` modifier prints the mtime with nanoseconds on APFS (`1796345146.462457957`). Same three fields, so the `cut -d' ' -f3-` and `comm -3` lines are unchanged.
- Header: the claim stays, worded to name what counts as a change: a path that appeared, vanished, or was written (a bare `touch` counts).
- A `touch` with no content change keeps printing `CHANGED`. That is harmless: `skills/watch/references/events.md` item 6 already treats a card `index.md` change with no new comment as context.

Rejected: a content hash per file. It would also drop the `touch` noise, but it cost 0.33 seconds per burst against 0.055 seconds for `%Fm` on a 1229-card board, on every burst, for no event the watch acts on.

## Files

- `skills/watch/scripts/watch-boards.sh`: the `snap()` format (line 60) and the header sentence on what the diff sees.
- `tests/smoke.sh`: the two-write case in `sec_watch`.

## Verification

Smoke, in `sec_watch` beside the comment-post case and behind the same `fswatch` check: a card's `order` written twice, the second 0.6 seconds after the first and in the same whole second (start just after a second boundary), must print two `CHANGED` lines for that card. The watcher is stopped by its own PID, as the existing case does.

Scratch run: the repro above against a copy of the script with `%Fm` printed 9 `CHANGED` lines for 9 writes.

## Done when

- `snap()` uses `%Fm`, and the header's claim holds.
- The smoke two-write case passes, and fails against the old `%m` format.

## Risks

- A volume with one-second timestamps (HFS+, some network shares) still loses a same-second same-size write. Boards normally sit on APFS, including iCloud Drive's local copy.
- The fallback in `skills/watch/references/arming.md` (a 2-second `sleep` loop when fswatch is absent) reuses the same snapshot, so it gains the fix with no edit.
- The smoke case depends on timing. Starting just after a second boundary leaves about 0.4 seconds of margin.

## Recommendation

Build: a one-format change, confirmed by the repro and its fix on a scratch board.
