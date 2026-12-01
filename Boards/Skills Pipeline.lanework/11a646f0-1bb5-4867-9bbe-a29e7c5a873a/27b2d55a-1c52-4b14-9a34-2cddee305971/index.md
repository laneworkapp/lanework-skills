---
schema: 1
kind: card
title: "Checks for an ask with no waiting mark miss asks that have no leading handle"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-01T17:12:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T17:12:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The checks that look for an ask with no `waiting` mark find an ask by an `@` at the start of its first line. Once asks with options drop the handle, on boards whose guide allows it, those checks stop seeing them.

## What goes wrong

- A handle-free ask whose `waiting` line is missing is not reported. The same ask with a leading handle is reported.
- It only hides a card. It never flags a wrong one.
- `post-ask.sh` always writes `waiting`, so this bites only when an agent posts an ask another way or removes the mark.

## Files under `skills/`

- `work/scripts/lint-waiting-clears.sh`
- `watch/scripts/arm-pass.sh` (its `unmarked` class)
- `work/references/sweep.md` (the "Ask, no mark" row)
- `discovery/scripts/settle-question.sh` (`newest_ask`)
- then, once those read the shape: `discovery/references/conduct.md`, `discovery/templates/board.md`, `plan/templates/board.md`, which still say an ask leads with a handle

## Proposal

Each check asks `lint-ask.sh --shape` (added by the handle-free asks card) whether a comment is an ask, on boards where `handle_free_enabled` is true, and keeps the leading `@` test everywhere else.

## Verified by

`tests/smoke.sh`: on a scratch board at the gating guide version, a handle-free ask with its `waiting` line removed is reported by the clear lint and classed `unmarked` by the arm pass; below the gate, output is unchanged.

## Done when

- A handle-free ask with no `waiting` mark is reported by `lint-waiting-clears.sh` and by `arm-pass.sh` on a gated board.
- `settle-question.sh` finds a handle-free ask as the newest ask.
- Below the gate every one of these behaves as today.
- Smoke has a case for each.
