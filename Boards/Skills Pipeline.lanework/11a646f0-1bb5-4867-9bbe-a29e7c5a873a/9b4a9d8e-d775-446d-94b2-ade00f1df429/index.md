---
schema: 1
kind: card
title: "Watch rules do not say whether item 2 or item 9 wins when an out-of-scope lane's own body is edited"
order: 10240
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T09:04:33Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T09:04:33Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The watch's event rules do not say which of two items wins when the owner edits the body of a lane that is out of scope.

## What is wrong

`skills/watch/references/events.md` item 2 reads "A change in a lane whose body marks it out of scope: read for context, never answer, move or farm". Item 9 says that a changed sheet, lane body or guide is re-read whole, and that "Which lanes agents work, or a lane's scope, changed" means re-running `scripts/arm-pass.sh` on that board.

Suppose the owner edits an excluded lane's own `index.md` to bring the lane back into scope. The path is a change in that lane, so item 2 applies to it, and items are read in order. Item 2 skips the change, and item 9 never gets to reopen the lane. A careful reader re-reads the body and resolves it, but the two items never say which one wins.

## Proposal

In item 2, state that an edit to the lane's own `index.md` is item 9, not a change in the lane for this purpose. A card inside the lane stays under item 2.

## Files

- `skills/watch/references/events.md`: item 2 ("Skip excluded lanes.") and, if the wording needs a pointer back, item 9 ("Sheet, lane body or guide changed").
- `README.md`: the watch word counts, which `tests/check-sizes.sh` checks against `wc -w`.

## Verification

Read the two items together for the case above and for a card edited inside an excluded lane: the first reaches item 9, the second stays skipped. `tests/check-refs.sh` and `tests/check-sizes.sh` pass.

## Done when

- Item 2 says an edit to an excluded lane's own body is item 9.
- A card change inside an excluded lane is still skipped.
- The README counts match `wc -w`.

## Risks

- Other files cite events items by number. Add the sentence to item 2 without renumbering anything.

## Source

A note from the review of [Watch has no rule for an edited lane body, board sheet or guide](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463).
