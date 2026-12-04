---
schema: 1
kind: card
title: "arm-pass and fm_value readers mishandle folded and tabbed titles"
order: 1024
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:55:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
## What is wrong

Scripts that read a title with `fm_value` see one line, so a title folded over two lines is cut to its first line. `arm-pass.sh` also prints the title inside its seven tab-separated fields, so a tab in a title shifts every field after it.

## Repro

On a throwaway board: a card titled `"tab<TAB>inside"` in an agent lane, then `arm-pass.sh <board>`: the line for that card has eight fields. A card whose title is folded over two lines prints its first line only.

## Files

- `skills/watch/scripts/arm-pass.sh`
- `skills/lanework/scripts/lib.sh` (`fm_value`)

## Done when

`arm-pass.sh` prints seven fields for any title, and every listing prints a folded title whole on one line.

Found while shaping [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), which fixes the same two faults in `read-board.sh` only.
