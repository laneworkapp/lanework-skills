---
schema: 1
kind: card
title: "The merge case no-driver control stopped once in a parallel smoke run and passed alone"
order: 14336
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:02:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:02:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Find out why the no-driver control in the merge case stopped once, and make it steady.

## What is wrong

In one full smoke run with the six groups in parallel, `tests/merge-case.sh` in `nodriver` mode stopped at `control: no conflict marker without the driver`: after a plain `git merge` of the two sides in a clone without the driver, `grep -rIl` found no `<<<<<<<` under the board. The same head passed the `merge` section alone (19 passed) and its whole group alone (150 passed) right after, and the change under test touched nothing in the merge skill or the case. Seen once, not reproduced, cause unknown.

## Proposal

Read the control: which of the case rows is meant to leave a content conflict with markers, and whether anything in it depends on timing, on the clock (the stamps are fixed, the commits are not), or on git settings outside the clone. Make the control assert on that one file, and print the merge output when it fails so the next stop explains itself.

## Files

- `tests/merge-case.sh`: the control after the merge, in `nodriver` mode.

## Verification

The `merge` section run twenty times in a row under load (another smoke group running beside it), all green.

## Done when

- The cause is named in the thread, or the control prints enough to name it at the next stop.
- Twenty loaded runs pass.

## Risks

- A cause that cannot be found: the card then ends with the better failure output only.

## Source

Seen in the full smoke run that gated [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) and [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397).
