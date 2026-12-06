---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:08:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T02:08:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the three filing scripts stamp their labels from the board's definitions and refuse when the board does not define them.**

- **Approach**: `file-ticket.sh`, `file-record.sh` and `file-question.sh` put their own labels on through `union_labels --strict`, the path `label-card.sh` already uses. Kind not defined, or value not listed by a closed kind → exit 1, nothing written, one message naming the kind and value, the values the board lists, and the founding template that holds the definition. Rank and icon come from the board: the inline copies in `file-ticket.sh` (42-45) and `file-record.sh` (40) and the hard stamps in `ticket-card.md`, `record.md` and `question-card.md` go. An open kind (`round`) takes any value once the kind is defined.
- **Not**: stamp and warn: the guide makes a closed kind's values exactly the listed ones, and a warning leaves the wrong label on the card. Not adding the missing definition to the board: its label config belongs to its owner. Not a flag mapping a renamed value to the script's own: [fc183865](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc183865-8cc8-454c-9ed1-33c77d69d493).
- **Split and order**: one worker. Commit 1: smoke cases for table rows 31 to 35, red. Commit 2: scripts and templates. Depends on [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70): same `union_labels` path and its error handling; build after it merges. `file-question.sh` is also edited on the `build-piped-body` branch: land after it or on its landing branch.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: on a board whose `ticket` kind lacks a value, whose `status` kind lacks `accepted`, and with no `round` kind: each script exits 1, the board digest is unchanged, the message names the kind. On a founded plan board and a founded discovery board: the cards are byte-identical to today's, with a board-side rank or icon change showing on the new card. `docs/scripts/plan.md` and `docs/scripts/discovery.md` updated in the same change; a CHANGELOG entry, since a board that filed before can now be refused.
- **Open calls**: boards founded before the `round` kind joined the catalog (v0.10.0) lose `file-question.sh` until the kind is added. Counsel's call is to refuse there too, with the template line in the message; the other route is to stamp an undefined kind with a note and refuse only a closed kind's unlisted value.
- **Back if**: `union_labels --strict` cannot produce a card byte-identical to today's on a founded board, or a founded board in this repo is refused.
