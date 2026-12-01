---
schema: 1
kind: card
title: "Checks for an ask with no waiting mark miss asks that have no leading handle"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-01T17:12:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T22:59:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-01T23:29:58Z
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

## Waits on

[Asks no longer need a leading handle once the app draws buttons without one](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380) merged: it adds `lint-ask.sh --shape` and `handle_free_enabled`, which this card calls.

## Risks

- **A record read as an ask.** A record whose first line holds a question mark above two option-shaped lines would be reported as an ask with no mark on a gated board. The same body is already refused at posting by the lint, so only older or hand-written comments can hit it.
- **Cost.** One `--shape` call per comment could slow the arm pass on a large board. The build measures the arm pass on a board of about a thousand comments before and after.
- **Discovery.** `settle-question.sh` is used on Discovery boards, whose asks always carry a handle today. The change must leave those untouched.

## Recommendation

Build it as proposed. No open question: the design follows the handle-free asks card, and whether the next release waits for this is the owner call at release time.
