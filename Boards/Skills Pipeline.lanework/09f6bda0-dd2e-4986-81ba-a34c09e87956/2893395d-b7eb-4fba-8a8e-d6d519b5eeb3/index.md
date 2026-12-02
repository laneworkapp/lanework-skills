---
schema: 1
kind: card
title: "The arm pass skips a comment file that starts with a byte-order mark"
order: 1024
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:25:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T10:47:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-02T11:17:12Z
---
`watch/scripts/arm-pass.sh` does not parse a comment file that starts with a UTF-8 byte-order mark. `work/scripts/lint-waiting-clears.sh` does. So the two disagree on such a comment: the lint reports an ask with no `waiting` mark, the arm pass does not class the card `unmarked`.

Found by the reviewer of [Checks for an ask with no waiting mark miss asks that have no leading handle](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/27b2d55a-1c52-4b14-9a34-2cddee305971). It predates that card and was left out of it.

## Impact

Small. The app and the skill scripts never write a byte-order mark; only a comment saved by an outside editor can carry one. It hides a card from the arm pass, and never flags a wrong one.

## Proposal

Strip a leading byte-order mark before the arm pass parses a comment, the way `lanework/scripts/lib.sh` and `discovery/scripts/settle-question.sh` already do. One line in the `row` function of `watch/scripts/arm-pass.sh`, and the same in its `has_waiting` check so a card file with a mark is read alike.

The board guide says files carry no byte-order mark and the app refuses such a file at load, so this only keeps the two skill scripts agreeing on a file an outside editor saved. Reporting such files as broken would be a new lint and is left out.

## Files under `skills/`

- `watch/scripts/arm-pass.sh` (the comment row parser and `has_waiting`)

Plus one case in `tests/smoke.sh`, section `arm_pass`. No README or prose change.

## Risks

Low. The change only widens what the arm pass reads. A comment with a mark that held an unmarked ask starts to show as `unmarked`, which is the intent.

## Verified by

`bash -n`, the new smoke case on a throwaway board (the same comment with and without the mark gives the same arm pass line), and the full smoke run.

## Done when

A comment file with a leading byte-order mark is read by the arm pass as the same file without it, with a smoke case.
