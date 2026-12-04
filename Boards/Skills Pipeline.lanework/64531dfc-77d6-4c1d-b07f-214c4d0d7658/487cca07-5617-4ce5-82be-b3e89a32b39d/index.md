---
schema: 1
kind: card
title: "move-card half-completes and label-card refuses on a card with a retired key"
order: 4096
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:45Z
---
## What is wrong

Both scripts treat any DEPRECATED line the validator prints for the card as their own failure, even when it comes from keys they did not write (`background`, `author`, `iconColor`, a bare-string `icon`, a label entry with no `kind`). The guide says such keys are left exactly as written. `move-card.sh` moves and restamps the card and then exits 1, so the card is moved and the caller is told it failed. `label-card.sh` exits 1 and writes nothing, so the card cannot be labelled at all.

## Repro

Hand-made card with `background:`, `author:`, `iconColor:` and `icon: hammer.fill`. `move-card.sh <board> <uuid> Done --model m`: exit 1, card now in Done. `label-card.sh <board> <card>/index.md newlabel --model m`: exit 1, nothing changed.

## Files

- `skills/work/scripts/move-card.sh:18-19` and its validator step
- `skills/work/scripts/label-card.sh`
- `skills/work/scripts/file-card.sh` shares the rule but writes a fresh card, so it is not affected
- Guide: `AgentGuide.swift:2950-2952`, `:2441-2443`

## Done when

A DEPRECATED line the script's own write did not introduce does not fail the script: it is printed as a note and the exit is 0. A line the write did introduce still fails. Smoke covers a card carrying each retired key through both scripts.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
