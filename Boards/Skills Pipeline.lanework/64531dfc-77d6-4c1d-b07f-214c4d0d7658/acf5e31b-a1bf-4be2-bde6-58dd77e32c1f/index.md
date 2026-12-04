---
schema: 1
kind: card
title: "move-card --clear-waiting still works though writing.md says nothing clears it"
order: 20480
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:13Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:57Z
---
## What is wrong

The guide says only the app clears `waiting`. `writing.md:73-81` records one owner's exception and ends with `Nothing else lets you clear it, move-card.sh --clear-waiting included`. The flag still exists and removes the key. `settle-question.sh` and `resolve-ticket.sh` also drop `waiting` when they close a card.

## Repro

`move-card.sh <board> <card> Done --model m --clear-waiting` on a card with `waiting`: the key is removed.

## Files

- `skills/work/scripts/move-card.sh:4`, `:42`
- `skills/work/references/writing.md:73-81`
- `skills/discovery/scripts/settle-question.sh`, `skills/plan/scripts/resolve-ticket.sh`
- Guide: `AgentGuide.swift:2850-2852`

## Done when

The flag and the text agree: the flag is removed, or `writing.md` names it as part of the exception. The two closing scripts are either listed in the same place as allowed clears or stop clearing. Open call for the owner: which.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
