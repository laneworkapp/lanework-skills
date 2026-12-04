---
schema: 1
kind: card
title: "move-card half-completes and label-card refuses on a card with a retired key"
order: 160768
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T14:58:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card stops `move-card.sh` and `label-card.sh` from failing on retired keys the card already carried, which they did not write and the guide says to leave as written.

## What is wrong

Both scripts count any `DEPRECATED` line the validator prints for the card as their own failure, including lines for keys already on the card (`author`, `iconColor`, a bare-string `icon`, a label entry with no `kind`). `move-card.sh` moves and restamps the card, then exits 1, so the card is moved and the caller is told it failed. `label-card.sh` exits 1 and writes nothing, so the card cannot be labelled at all. `start-card.sh` calls `move-card.sh`, so it fails on the same cards too.

Repro: a card with `author:`, `iconColor:`, `background:` and `icon: hammer.fill`. `move-card.sh <board> <uuid> Done --model m`: three DEPRECATED lines, exit 1, card now in Done. `label-card.sh <board> <card> newlabel --model m`: the same three lines, exit 1, card unchanged.

## Proposal

- One helper in `skills/lanework/scripts/lib.sh`, `deprecated_new <before> <after>`: the DEPRECATED lines of the after-run that the before-run lacks. Each line is compared from its `deprecated at` on, with numbers in its pointers read as `N`, and as a multiset (`comm -13` over sorted lists), so a path change (a lane move) or an entry that shifts position is not new.
- `move-card.sh`: run the validator on the card as read, before anything is written. A failure there refuses the move (exit 1, nothing moved), which also ends the half-completed move for a card that was already invalid. After the move, fail only on a validator failure or a line `deprecated_new` returns. Pre-existing lines print as one stderr note naming the heal (`skills/lanework/scripts/heal-board.py`), exit 0.
- `label-card.sh`: run the validator on the card as read in the same one-card staged board it already builds, then on the staged result. Same rule and same note.
- `skills/lanework/references/writes.md` § Every write: the validate line reads "no `DEPRECATED` line your write introduced"; one on a key you did not touch is left as written and healed apart (§ Healing already says when).
- `file-card.sh` writes a fresh card, so it keeps the plain rule.

## Files

- `skills/lanework/scripts/lib.sh`: `deprecated_new`.
- `skills/work/scripts/move-card.sh`: the before-run, the refusal, the new failure test and note, header lines on exit 1.
- `skills/work/scripts/label-card.sh`: the before-run, the new failure test and note, header.
- `skills/lanework/references/writes.md`: the validate line.
- `tests/smoke.sh`: cases in `sec_board_writes`.

## Verification

- `sec_board_writes`: a card carrying each retired key (`author`, `iconColor`, bare `icon`, a label entry with no `kind`) goes through `move-card.sh` and `label-card.sh`: exit 0, the note on stderr, the move and the label landed, every retired key byte for byte.
- A card that fails the validator as read: `move-card.sh` exits 1 and the card stays in its lane.
- A write that introduces a DEPRECATED line still fails: a stand-in validator on a throwaway board that prints one extra line for the after-run only.
- The repro rerun on a throwaway board from `mktemp -d`; `tests/smoke.sh` passes.

## Done when

- The repro card moves and is labelled, each with exit 0 and one note naming the pre-existing lines.
- A DEPRECATED line the write introduced still exits 1.
- `move-card.sh` never leaves a card moved with exit 1 for a card that failed validation before the move.

## Risks

- One more validator run per move and per label write (one Python start).
- A new retired line identical in shape to one already on the card is masked. No script writes a retired shape, so this cannot come from the script's own write.

## Recommendation

Build, before [ba9b6ce7](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba9b6ce7-1aca-44ee-9a26-3f78363d8064): both edit `label-card.sh`, and that card moves unreadable label entries to the tail, which the position-blind comparison here already covers.
