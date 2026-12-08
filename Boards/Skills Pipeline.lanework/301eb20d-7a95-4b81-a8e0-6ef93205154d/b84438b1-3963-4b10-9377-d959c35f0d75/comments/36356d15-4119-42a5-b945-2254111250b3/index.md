---
schema: 1
kind: comment
created:  {at: 2026-12-08T11:55:56Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-08T11:55:56Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: Proposal, first bullet. Say where the `--from` refusal sits: ahead of every refusal that depends on where the card is ("already in that lane", "a card folder of that id already in the destination"). On `main` fault 2 ends in "already in Active", exit 1; if that still wins, `start-card.sh` cannot tell it from a failed move of its own. Also say what a bad value does: not a lowercase uuid → exit 2; a uuid that names no lane → exit 4, as any lane the card is not in.
- **Change**: Verification, the `move-card.sh --from` case. Add: the card already in the destination and `--from` another lane → exit 4, the board byte for byte.
- **Change**: Proposal, second bullet. The undo's own move back passes `--from` the working lane. Without it the undo has fault 1 in reverse: a card moved out of the working lane between the undo's look and its move is pulled back to the source lane. Exit 4 there = nothing moved, the lane reported as found, the lease released. One case in Verification, with the stand-in that holds the move back.
- **Change**: Files. Add `skills/lanework/references/writes.md`: its "Exit codes, every script" line lists 2, 1, 3 and 64, and a writer that exits 4 makes it wrong. With it, `README.md` § Sizes for that file. [The refused-start card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) edits the same two files.
- **Change**: Proposal, fourth bullet, and Done when, second line. The report is the exit trap's, which runs on a failed start as well as an interrupted one: write "a failed or interrupted start". The stake's own line ("not started: lease.sh stake exit …") is out of scope and stays: no START can exist before the stake. As written, "never" reads as covering it.
- **Change**: Risks, shared files. Two cards are named; four more in Approved edit `move-card.sh` or `start-card.sh`: [the board scripts path](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb), [here-documents](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9e39ffa3-c536-4d45-8183-0dae500ff484), [a stamp value that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0), [a body file that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0). Link each, and state the order as a rule: branch from `main` after whichever of them is in flight has landed, never beside one.
