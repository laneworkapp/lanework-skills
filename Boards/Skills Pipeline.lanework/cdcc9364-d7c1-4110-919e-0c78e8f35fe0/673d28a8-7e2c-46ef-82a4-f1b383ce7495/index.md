---
schema: 1
kind: card
title: "A refused start-card leaves the card with a rewritten modified stamp"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
A card that `start-card.sh` refuses is back in Approved with no lease and no START, but its `modified` stamp stays rewritten.

## What is wrong

When `move-card.sh` refuses a card (for example one that fails the board validator as read), `start-card.sh` undoes its work in its `cleanup` trap. The card stays in Approved, the lease is released, and no START is posted. Its `modified` stamp, however, is no longer the original.

The stamp is written by `skills/lanework/scripts/lease.sh`, not by `start-card.sh` or `move-card.sh`. `write_card` rewrites `modified` whole (`LW_M="modified: {at: $now, by: $by}"`) on every stake, renewal and release, as `skills/lanework/references/writes.md` says. A refused start is a stake followed by a release, so two restamps. The move never ran, so `move-card.sh` wrote nothing. The behaviour predates the retired-keys work.

## Proposal

Do not restore the stamp. Restoring would mean `start-card.sh` writing an old stamp back, which breaks the rule that every stamp comes from the clock, and it adds a third unlocked write on a card the app may be editing. The stamp also truthfully records that a lease write touched the card.

Document it instead: one sentence in the `start-card.sh` header and in the Lease writes line of `skills/lanework/references/writes.md`, saying a refused start leaves `modified` restamped by the stake and release.

An optional smaller step avoids the common cause: have `start-card.sh` run the board validator on the source card before the stake, as `move-card.sh` does, so an invalid card is refused with nothing written.

## Files

- `skills/work/scripts/start-card.sh`: header comment, and the optional pre-check.
- `skills/lanework/references/writes.md`: the Lease Writes line.
- `tests/smoke.sh`: a case if the pre-check is added.

## Verification

Run `start-card.sh` on a card invalid as read. With the pre-check, the card file is byte-identical afterwards. Without it, only `modified` differs.

## Done when

- The behaviour is documented in one place, linked from the other.

## Risks

- The pre-check duplicates the validator call in `move-card.sh`; keep one wording.

## Source

A note from the review of [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d).
