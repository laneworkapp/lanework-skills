---
schema: 1
kind: card
title: "label-card leaves stale and duplicate label entries on the card"
order: 175104
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T18:19:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card makes a labels write re-stamp and fold the card's existing entries, as the guide and the app's own labels writer do, and stops `label-card.sh` relaying out keys it did not touch.

## What is wrong

The guide says to re-stamp the whole list on the card's next labels write and that a card carries `Bug` or `bug`, never both. `union_labels` (`skills/lanework/scripts/lib.sh`) appends the new entries and writes every existing one back as it was. `label-card.sh` then runs `compact_fm` over the whole frontmatter, so a block-form `waiting` comes back as a flow line it was never asked to change, against the guide's "don't reformat content you didn't change".

Repro: on a board whose `type` kind defines `Bug` (rank 1, icon ladybug), a card with `labels: [{text: bug, rank: 9, color: red, kind: {type: type, text: Type, color: red}}, {text: Bug, kind: {type: type}}]` and a block-form `waiting`. `label-card.sh <board> <card> newone --model m`: exit 0, both entries remain, `rank: 9` stays, neither picks up the definition's icon, and `waiting` is rewritten as one flow line.

## Proposal

- `union_labels`, when it adds anything, writes the list the way the app's `setLabelEntries` does (`Storage/LabelsField.swift`): each readable entry of the card re-stamped from the board's definitions (`flattened` in `skills/lanework/scripts/heal-board.py`, the port the heal already uses), the new entries after them, duplicates by kind and text folded case-insensitively with the first spelling kept, and every entry the reader cannot read kept as written at the tail. That is the one label model, so `file-card.sh --label`, the filing scripts and lane defaults get it too.
- Nothing to add stays a no-op: nothing written and nothing re-stamped, since the guide re-stamps on a write, never on a read.
- An extra value of a `single` kind already on the card stays. Trimming it is the heal's H14, run only on the owner's word.
- `label-card.sh` drops its `compact_fm` call. `union_labels` already emits `labels` in the compact form, and `modified` is written on one line, so no other key is relaid out.

## Files

- `skills/lanework/scripts/lib.sh`: `union_labels` re-stamps, folds and keeps unreadable entries at the tail. Its header comment says so.
- `skills/work/scripts/label-card.sh`: no `compact_fm`. The header says the existing entries are re-stamped.
- `skills/lanework/references/writes.md` § Every write, labels line: a labels write re-stamps the card's list (pointer to the guide), unlike H13, which reaches every card.
- `tests/smoke.sh`: cases in `sec_board_writes`.

## Verification

- `sec_board_writes`, the repro: after `label-card.sh`, one `Bug` entry stamped `rank: 1` with the ladybug icon and the kind from the definition (its own `color: red` kept, as the app's flatten keeps a colour the definition does not state), then `newone`. `waiting` byte for byte. The board validates.
- An entry with no `kind` stays as written, at the tail.
- A label already on the card: exit 0, file byte-identical.
- The repro rerun on a throwaway board from `mktemp -d`; `tests/smoke.sh` passes.

## Done when

- The repro card ends with one `Bug` entry re-stamped from the board, the new label, and its `waiting` untouched.
- `label-card.sh` relays out no key but `labels` and `modified`.

## Risks

- A card whose owner hand-tuned an entry (a rank or icon off the definition) loses that tuning on the next labels write. That is what the guide and the app's own writer do.
- Every script that unions labels now re-stamps the card's entries. On a fresh card that holds only the lane's defaults this changes nothing.

## Recommendation

Build after [487cca07](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d): both edit `label-card.sh`, and that card's position-blind DEPRECATED comparison covers an unreadable entry moving to the tail here.
