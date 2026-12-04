---
schema: 1
kind: card
title: "Writers ignore the guide's version gates for the ask key and for waiting lists"
order: 5120
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:42:09Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:12:09Z
---
## What is wrong

The guide sets two gates the scripts do not hold:

1. The `ask` key is written only on a board whose guide is v130 or later. `migrate-asks.py` has no version check (the skill gates it in prose only), and `post-comment.sh --ask` has none either.
2. A `waiting.for` list is written only on a board at v105 or later, because an older build reads a list as no one and never clears it. `post-ask.sh` writes the list on any board.

## Repro

Board with `CLAUDE.md` line 1 at `lanework-agent-guide v129`: `migrate-asks.py` reports `converted 22, skipped 5`; `post-comment.sh --ask K` writes `ask:` with exit 0. Boards stamped v100, v104, v110, v129: `post-ask.sh ... --for rzen --for bob --option 'A: x' --option 'B: y'` writes `waiting: {for: [rzen, bob], ...}` on all four.

## Files

- `skills/migrate/scripts/migrate-asks.py`, `skills/migrate/SKILL.md`
- `skills/work/scripts/post-comment.sh` (`--ask`)
- `skills/work/scripts/post-ask.sh`, `skills/lanework/scripts/lib.sh:136`
- Guide: `AgentGuide.swift:2778-2780`, `:2838-2840`

## Done when

`migrate-asks.py` and `post-comment.sh --ask` refuse below v130 with a line naming the board's version (an override flag for migrate is the owner's call). `post-ask.sh` with two or more `--for` handles on a board below v105 refuses or writes one handle, as shaping decides. Smoke covers each gate on both sides of its number.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
