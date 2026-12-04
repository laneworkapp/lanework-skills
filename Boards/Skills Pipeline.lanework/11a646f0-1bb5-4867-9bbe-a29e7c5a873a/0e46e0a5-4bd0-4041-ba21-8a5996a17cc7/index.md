---
schema: 1
kind: card
title: "post-ask refusal misplaces the fault and a repeated --for handle is not removed"
order: 12288
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:01:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:01:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
`post-ask.sh` words its older-guide refusal as if the gate itself misreads a waiting list, and does not remove a handle given twice.

## What is wrong

Two small faults in the same script, `skills/work/scripts/post-ask.sh`.

- Line 60 refuses several `--for` handles below the waiting-list gate with "below $WAITING_LIST_GUIDE, which reads a waiting list as no one". Grammatically the gate version is what "reads a list as no one", but it is the older build that does that. A reader takes it that the gate itself has the fault.
- A duplicated handle is not deduplicated. `--for kim --for kim` is refused below the gate, because the count is 2, and written as `[kim, kim]` at or above it. The list was never deduplicated, so this is older behaviour.

## Proposal

- Reword to name the older build, for example "below 105: an older build reads a waiting list as no one".
- Remove repeated handles (compared ignoring case) right after the `--for` check at lines 51 to 55, so one handle counts as one for the gate and for the written list.

## Files

- `skills/work/scripts/post-ask.sh`: the refusal at line 60 and the handle check near line 51.
- `tests/smoke.sh`: the gate cases for several handles (the loop over guide versions near line 2792) and a case with a repeated handle.

## Verification

Smoke: `--for kim --for kim` on a board below and at or above the gate writes one handle and is not refused; two different handles below the gate still refuse with the new wording.

## Done when

- The refusal names the older build as the one that misreads the list.
- A repeated handle is written once, on every board.

## Risks

- A guide that already carries `[kim, kim]` on a card is not rewritten here.

## Source

A note from the review of [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397).
