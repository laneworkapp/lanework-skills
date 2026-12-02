---
schema: 1
kind: card
title: "The arm pass skips a comment file that starts with a byte-order mark"
order: 1024
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:25:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T00:25:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
`watch/scripts/arm-pass.sh` does not parse a comment file that starts with a UTF-8 byte-order mark. `work/scripts/lint-waiting-clears.sh` does. So the two disagree on such a comment: the lint reports an ask with no `waiting` mark, the arm pass does not class the card `unmarked`.

Found by the reviewer of [Checks for an ask with no waiting mark miss asks that have no leading handle](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/27b2d55a-1c52-4b14-9a34-2cddee305971). It predates that card and was left out of it.

## Impact

Small. The app and the skill scripts never write a byte-order mark; only a comment saved by an outside editor can carry one. It hides a card from the arm pass, and never flags a wrong one.

## Files under `skills/`

- `watch/scripts/arm-pass.sh` (the comment row parser)

## Done when

A comment file with a leading byte-order mark is read by the arm pass as the same file without it, with a smoke case.
