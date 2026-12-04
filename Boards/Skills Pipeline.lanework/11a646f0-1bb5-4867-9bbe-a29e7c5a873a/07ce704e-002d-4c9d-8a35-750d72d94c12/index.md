---
schema: 1
kind: card
title: "migrate-asks refuses with a guide line of ? and the wrong remedy when lib.sh cannot be read"
order: 11264
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:01:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:01:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
`migrate-asks.py` blames the board and sends the reader to the app when the real fault is that `lib.sh` cannot be read.

## What is wrong

`skills/migrate/scripts/migrate-asks.py` reads the board's guide line through `lanework/scripts/lib.sh` (`below_gate()`, lines 413 to 425). When `lib.sh` cannot be sourced (a lone copy of the script, with no sibling `lanework/` folder), the function returns `("?", "?")` at lines 421 and 425 and the script fails closed, which is right. But the refusal text at lines 453 to 454 still says "this board's guide line is ?, below ?" and gives the remedy "open the board once in the current Lanework app". `skills/migrate/SKILL.md` step 1 then tells the agent to send the user to the app. The captured bash error is dropped.

Measured: a lone copy refuses with that line, exit 1, and exit 0 under `--dry-run` with the same note. A normal side-by-side or symlinked install cannot reach it.

## Proposal

Tell the two faults apart. When the shell exits 3 (the `|| exit 3` after the source), print a separate refusal: "cannot read lanework/scripts/lib.sh: install the skills side by side", exit as for a refusal, and keep the guide-line message and the app remedy for a board that is really below the gate.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `below_gate()` and the refusal at lines 453 to 454.
- `tests/smoke.sh`: a case running a lone copy of the script.

## Verification

Smoke case: a copy of `migrate-asks.py` in an empty folder, run on a throwaway board. The output names `lib.sh`, not a guide line, and nothing is written.

## Done when

- A script that cannot read `lib.sh` says so and does not mention the app.
- A board below the gate still gets the existing message.

## Risks

- `--dry-run` currently exits 0 on this fault; keep that or document the change.

## Source

A note from the review of [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397).
