---
schema: 1
kind: card
title: "read-board is too slow on a large board"
order: 9216
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:09:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
---
## What is wrong

`read-board.sh` took 5.6 seconds on a 146-card board and did not finish within 120 seconds on a 1229-card board. The skills tell agents to read a board in one pass with it, so a large board stalls every session that follows the rule.

## Repro

Time `read-board.sh` on a throwaway copy of a board with over 1000 cards, most of them in Done.

## Files

- `skills/lanework/scripts/read-board.sh` (per-card subprocesses)

## Done when

A 1200-card board reads in a few seconds, with the same output as today on the smoke boards. Shaping decides the means: one awk or Python pass, or skipping Done by default.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
