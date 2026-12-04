---
schema: 1
kind: card
title: "label-card drops a comment inside a block labels list, and a case-only match adds nothing"
order: 5120
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T18:18:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T18:18:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Writing a card's block-form `labels` list drops a comment line that sits inside the list. Adding a label that matches a kindless entry except for case does nothing, with no message.

Both were there before the label-entries fix and are outside what it changed.

## Proposal

- `skills/lanework/scripts/lib.sh`: a write of the `labels` list keeps a comment line inside a block list, or the header of `skills/work/scripts/label-card.sh` says it is dropped.
- `label-card.sh`: adding a value that differs from a kindless entry only by case either says it is already there or writes it; pick one and say so in the header.
- Two wording points in `lib.sh`: the comment "Run it before compact_fm" is now true only of `file-card.sh`, and `skills/lanework/references/writes.md` does not say that an unreadable entry is written back as it was.
- A smoke case in `sec_board_writes` for each behavior.

## Source

Notes from the review of [label-card leaves stale and duplicate label entries on the card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba9b6ce7-1aca-44ee-9a26-3f78363d8064).
