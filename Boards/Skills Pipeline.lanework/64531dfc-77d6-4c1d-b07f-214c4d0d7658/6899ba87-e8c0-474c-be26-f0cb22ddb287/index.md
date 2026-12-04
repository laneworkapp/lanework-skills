---
schema: 1
kind: card
title: "The watch misses a second edit made in the same second with the same size"
order: 11264
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:51Z
---
## What is wrong

The snapshot is `stat -f '%m %z %N'`: whole-second mtime and size. Two writes to one file inside a second that leave the size unchanged look like one, so the second is never reported. The script header says the diff sees every path that changed. The reverse also holds: a bare `touch` prints `CHANGED` with no content change.

## Repro

Card with `order: 1024`. Set `order: 1111`, wait 0.62 seconds within the same second, set `order: 2222`. Three runs, one `CHANGED` line each; the second write was never reported.

## Files

- `skills/watch/scripts/watch-boards.sh:60` (snapshot), `:93` (`comm -3`)

## Done when

The snapshot tells the two writes apart (sub-second mtime via `%Fm`, or a content hash), and the header's claim holds. A smoke case does the two-write repro.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
