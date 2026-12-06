---
schema: 1
kind: card
title: "A refused start-card leaves the card with a rewritten modified stamp"
order: 7168
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-06T02:11:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
`start-card.sh` makes every refusal it can know from the board and the START file before it stakes, so a refused start leaves the card as it was.

## What is wrong

`start-card.sh` stakes first and learns of a refusal from `move-card.sh` or `post-comment.sh` afterwards. The undo moves the card back and releases the lease, but the stake and the release have each restamped `modified` (`write_card` in `lease.sh`). The release does that by design (`lanework/references/writes.md` § Lease). The fault is the order.

Measured on throwaway boards at `88fea03f`, each from Approved. Every refused row exited 1 with no lease, no START and `modified` rewritten.

| input | refused by |
|---|---|
| a card the validator fails as read | `move-card.sh` |
| a folder of the card's id, with no `index.md`, in the working lane | `move-card.sh` |
| a source lane with no `kind: lane` | `move-card.sh` (`find_card`: 0 cards match) |
| a START with `Options:` and two `- Label: text` lines | `post-comment.sh` (look-alike) |
| a START linking `](attach:plan.md)` | `post-comment.sh` (no `--attach` file) |

The stake and release also run `compact_fm`, so a card with a block-form `icon` came back with that key rewritten too.

## Proposal

All checks run before the stake, after the session and `lease.sh` checks. Exit 1, nothing written, each message as the refusing script words it.

- **Only when a move is due** (a re-start moves nothing):
  - the source lane is `kind: lane`;
  - the working lane holds no folder of the card's id;
  - the board's validator passes the card as read, when the board has one and the card's first line is `---` (otherwise the stake refuses, as today). `DEPRECATED` alone passes.
- **Always**: the START file passes `post-comment.sh --check`, a new flag. It runs the refusals that need only the arguments, the body and the board, then exits: no same-second test, no lease check, no write, silent on a pass. One copy of the lint, look-alike and attach rules, so nothing drifts.
- **No restore.** A failure no check can foresee (a race, a failed `mv`, a lost lease, a signal) leaves `modified` restamped: a lease write did land, and every stamp comes from the clock. The `start-card.sh` header says so once, and the Writes line of § Lease links it.

Rejected: writing the old stamp back; lease writes that skip `modified`; the validator inside `lease.sh`; copying the attach-link parser into `start-card.sh`; refusing any `attach:` text, which would refuse a START that only quotes one in code.

## Files

- `skills/work/scripts/start-card.sh`: the checks; header (order of refusals, the restamp sentence).
- `skills/work/scripts/post-comment.sh`: `--check`; usage and header.
- `skills/lanework/references/writes.md`: § Lease, Writes line, the link.
- `docs/scripts/work.md`: `post-comment.sh` input row; `start-card.sh` exit 1 rows and the restamp note.
- `tests/smoke.sh`: the cases below. Case 4 of `sec_start_card` forces its move failure with the folder this change refuses early: switch it to a read-only working lane.
- `README.md`: § Sizes for `writes.md`.

`lease.sh`, `move-card.sh` and `lib.sh` do not change.

## Verification

In `sec_start_card`, on throwaway boards.

- Each of the five inputs above: exit 1, the board byte for byte, no lease memory, no comment. Red first: `modified` differs.
- The same inputs given to `move-card.sh` or `post-comment.sh` alone are refused too.
- A card with retired keys starts. A board with no validator starts. A re-start of an invalid card in Active behaves as before.
- `post-comment.sh --check` on a good body: exit 0, no output, nothing written.
- A move failing at its `mv` (existing case): the card, compact as filed, differs in `modified` alone.
- Sections: whatever `tests/scope.sh main` names.

## Done when

- The five refusals leave the board byte for byte.
- A later failure's restamp is stated in the `start-card.sh` header and linked from § Lease.

## Risks

- A card whose only fault is on a line the stake overwrites starts today and would be refused. Measured with `modified: [1, 2]`: validator exit 1, start exit 0. Proposed: accept it, as `move-card.sh` already refuses such a card.
- A card this session lost, given one of these inputs, exits 1 rather than 3, and that call posts no **Lease lost** record. The next lease call does.
- Another session's card with one of these inputs is refused for the input, not for the holder.
- Shared files: branch after [the restamp keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`tests/smoke.sh`) and [the stderr lines card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) (`post-comment.sh`). Never in parallel with [the lease card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0) (§ Lease).

## Open calls

None.

## Recommendation

Build, once [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495/dd5d5d61-1de6-44b6-b040-b46193d2fe8c) is amended: its own "Back if" is met by the three extra refusals and the first risk.

## Source

A note from the review of [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d).
