---
schema: 1
kind: card
title: "Watch has no rule for an edited lane body, board sheet or guide"
order: 10240
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:48Z
---
## What is wrong

`watch-boards.sh` reports every changed `.md`, so an edit to a lane `index.md`, the board `index.md` or the guide prints a `CHANGED` line. `references/events.md` items 1 to 8 cover card and comment paths only. `arming.md` says lane bodies are read once so wake-ups act without re-reading. So when the owner edits a lane body to take the lane out of agent scope, or an app update refreshes the guide, the watch has no defined reaction and goes on acting on what it read at arming.

## Repro

On a watched throwaway board, append a line to `CLAUDE.md` and rewrite a lane `index.md`: each prints one `CHANGED` line that matches no rule in `events.md`.

## Files

- `skills/watch/scripts/watch-boards.sh:60`
- `skills/watch/references/events.md:5-17`
- `skills/watch/references/arming.md`

## Done when

`events.md` says what the watch does for each of the three paths (re-read the lane body, the sheet, or the guide and its version before the next write). Not established: how often the app rewrites the guide files, which sets how noisy the rule may be.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
