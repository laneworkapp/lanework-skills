---
schema: 1
kind: card
title: "start-card.sh overrides a move made mid-start, and calls a vanished card not started"
order: 2048
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-08T02:25:04Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T11:58:04Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`start-card.sh` leaves a card where someone else put it during a start, and no longer says "not started" about a card it cannot find.

## What is wrong

Run on throwaway boards on `main`.

1. **A move during the start is overridden.** A second process moved the card from Approved to Done while the stake was waiting. The start exited 0, pulled the card from Done into Active and posted the START. `move-card.sh` takes a card from whatever lane it is in.
2. **Someone else's move into Active is undone.** The card was moved into Active just before the script's own move. That move failed with "already in Active", and the undo sent the card back to Approved. The undo treats any card found in Active as one it moved.
3. **A card gone is reported as not started.** The card was trashed after the START landed, then the start was interrupted. The message said "no START by this call", but the START is on the trashed card.

Faults 2 and 3 were forced by injected steps. The raw "No such file or directory" first reported with fault 1 did not show in these runs.

## Proposal

- `move-card.sh` gets `--from <lane folder name>`. A card that is not in that lane is not moved and no `--comment` is posted: exit 4, one line naming the lane it is in. This refusal comes before every other refusal that depends on where the card is ("already in that lane", "a card folder of that id already in the destination"). It is checked again at the fresh lookup just before the write. A value that is not a lowercase uuid is exit 2. A uuid that names no lane is exit 4, like any lane the card is not in. A folder name, not a title, so no title reading is involved.
- `start-card.sh` passes `--from` with the lane it checked. On exit 4 the undo moves nothing, also when a signal arrived during the move. The lease this call staked is released as today.
- The undo's own move back passes `--from` the working lane, so a card moved out again meanwhile is not pulled back. Exit 4 there: nothing moves, the lane is reported as found, and the lease this call staked is released.
- A re-start moves nothing, so after the stake it checks that the card is still in the working lane. If not: exit 1, no START.
- When a failed or interrupted start, past the stake, cannot find exactly one card of that id, it says so and that whether the START landed is unknown. It undoes nothing and does not say "not started". A failed stake keeps its own "not started" line and the report after it, since no START can exist before the stake.

## Files

| path | change |
|---|---|
| `skills/work/scripts/move-card.sh` | `--from`, exit 4; usage and header |
| `skills/work/scripts/start-card.sh` | pass `--from`, on the undo too; no move back after exit 4; the re-start check; the gone-card message; header |
| `docs/scripts/work.md` | the flag and exit code; the two `start-card.sh` outcomes |
| `skills/lanework/references/writes.md` | exit 4 in the "Exit codes, every script" line |
| `README.md` | § Sizes for `writes.md` |
| `tests/smoke.sh` | the cases below, in `sec_start_card` |

## Verification

Cases first, failing on `main`.

- Card moved to Done while the stake waits (a background move, `LEASE_TEST_STAKE_WAIT`): exit 1, card stays in Done, no START, no lease.
- Card moved into Active the same way: exit 1, card stays in Active, no START, no lease.
- A re-start with the card moved to Done during the stake: exit 1, no START.
- Interrupted after the START with the card trashed: the message says the outcome is unknown.
- A card moved out of Active while the undo's move back is held (the smoke stand-in for `move-card.sh`): the card stays where it was put, no lease of this call's, the lane reported.
- `move-card.sh --from` alone: the right lane moves; a wrong lane exits 4 with the board byte for byte; so does a card already in the destination with `--from` another lane. A value that is not a uuid exits 2; a uuid that names no lane exits 4.
- The sections `tests/scope.sh main` names.

## Done when

- A card moved by someone else during a start stays where they put it, and gets no START when the move is seen.
- Past the stake, a failed or interrupted start never reports a card it cannot find as "not started".
- The cases above pass, and the failing ones were seen failing.

## Risks

- This narrows the window and does not close it: no lock is shared with the app. A move after the script's own move still gets the START.
- A refused start restamps `modified` through the stake and release, as [the refused-start card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) accepts for races.
- Shared files. Build after [the refused-start card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) and [the lane title card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5dc35449-ad1c-4151-a881-8b8f6dbc15c4), both High. Also in Approved and editing `move-card.sh` or `start-card.sh`: [the board scripts path](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb), [here-documents](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9e39ffa3-c536-4d45-8183-0dae500ff484) and [a body file that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0). [A stamp value that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) changes what both scripts refuse, through `lib.sh`. The refused-start card also edits `writes.md` and its size line. Rule: branch from `main` after whichever of these is in flight has landed, never beside one.

## Open calls

None.

## Recommendation

Build: small, and fault 1 happens with two ordinary processes, undoing a person's move past the Approved gate.

## Source

Found in review of the `work` batch of [One frontmatter reader](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced). Faults 1 and 3 are older than that work. Fault 2 was found while shaping.
