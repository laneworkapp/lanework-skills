---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:09:29Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:09:29Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Plan, and FAIL-BEFORE recorded: the new `sec_board_writes` cases fail on the unchanged scripts with the card's observable.**

- **Plan**: cases first, then `deprecated_new` in `lib.sh`, a validator run on the card as read in `move-card.sh` (refusal) and `label-card.sh`, a note for lines the card already carried, the `writes.md` validate line, README sizes.
- **Evidence**: `--only board_writes` at 51f7e441 (merge-base): 24 ok, then stop line `label-card.sh on a card with retired keys: want exit 0, a note naming heal-board.py, the label landed and every retired key as written (rc 1)`, the DEPRECATED lines on stderr (author, iconColor, bare icon, kindless label entry), exit 1. Raw run: `fail-before.txt` in the build dir for slug retired-keys. Measured.
- **Decided**: `deprecated_new` is an awk multiset over keys normalised from `deprecated at` on (`/N` for numeric pointer segments), so it returns the original lines and runs on bash 3.2 with BSD awk. `move-card.sh` runs the as-read check before the lease check and any write.
