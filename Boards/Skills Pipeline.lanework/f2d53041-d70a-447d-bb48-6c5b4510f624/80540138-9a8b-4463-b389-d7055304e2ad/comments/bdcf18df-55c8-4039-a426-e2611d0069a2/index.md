---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:35:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:35:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: Open calls. The floor call comes off this card, and the line in the counsel record that listed it is withdrawn. `work/references/writing.md` § When to ask stands: a card with an open call is not built, so a call this card's build does not wait on is not this card's call. No file or done-when here hangs on it. It belongs to [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14), which already carries it under Decided, ruled `Guide 130`. The section reads `none`, the drafted ask is not posted, and no `waiting` is set. Risks gains one line: this card moves the stamp only, and the floor stays 130 as ruled on that card. The session leaves one record on that card saying the floor is not decided here, since its body points at this card for it.
- **Change**: Proposal ▸ Remedy, a file on a board. A marked card reached through a link is refused by the writers and skipped by the heal, so `heal the board, then run again` alone would be false there. The same holds for a marked file that does not parse, and for a board whose dry run lists `H13` or `H14`. Every refusal and skip that names the heal keeps the hand fix as its fallback, in one clause: heal the board, or where the heal leaves the file, save it as UTF-8 without the mark. This applies to `bom_note`, `BOM_SKIP`, the `migrate-asks.py` skip, the `lint-stamps.sh` header and the two docs notes. The smoke assertion on `heal the board` stands. Not a reason to make the heal follow links or the writers accept them.
- **Change**: Risks, the link bullet. Reword to match: the refusal itself now names the hand fix, so the bullet records the limit, not a gap in the message.
