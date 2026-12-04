---
schema: 1
kind: card
title: "label-card leaves stale and duplicate label entries on the card"
order: 19456
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:59Z
---
## What is wrong

The guide says a labels write re-stamps the whole list from the board's definitions, and that a card carries `Bug` or `bug`, never both. `label-card.sh` adds the new labels and leaves every existing entry as it was, with no warning.

## Repro

Card labels `[{text: bug, rank: 9, color: red, kind: {type: type, text: Type, color: red}}, {text: Bug, kind: {type: type}}]`. After `label-card.sh <board> <card> newone --model m` (exit 0) both entries remain, and `rank: 9` and `color: red` are not re-stamped from the board's `type` definition.

## Files

- `skills/work/scripts/label-card.sh`, `skills/lanework/scripts/lib.sh` (`union_labels`)
- Guide: `AgentGuide.swift:2370-2374`

## Done when

A labels write re-stamps existing entries from the board's definitions and folds entries that differ only in case, or prints a line naming what it left alone. Smoke covers the repro. Related and for the same shaping: the script also re-lays out `waiting` and existing entries it was not asked to touch, against the guide's `don't reformat content you didn't change` (`AgentGuide.swift:2626-2627`).

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
