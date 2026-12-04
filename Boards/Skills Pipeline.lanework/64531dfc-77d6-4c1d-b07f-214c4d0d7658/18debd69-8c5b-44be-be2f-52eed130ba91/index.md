---
schema: 1
kind: card
title: "heal-board reads through a byte-order mark where the app's healer does not"
order: 14336
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T12:09:23Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card makes `heal-board.py` read a file that starts with a byte-order mark the way the board's own healer does, so the two write the same bytes, and fixes one wrong word in its `--apply` error.

## What is wrong

The port drops a leading BOM on every read, its cross-file reads included (`config_of`, `used_root_kinds`, the H20 stack pass). The board's healer (`.schema/bin/lanework-heal.py`, heal v10) decodes byte for byte, so a marked file has no frontmatter: it is a skip, and it feeds nothing to other files' repairs. On the same board the two healers then write different bytes.

Also, `--apply` without `--model` prints `the restamp names who healed`. A heal never restamps. The board's healer says `the record names who healed`.

## Repro

Both run on copies of the app's heal fixtures under `mktemp -d`, the board's healer and the port side by side.

1. H06 `priority-added-to-a-block-config-with-one-line-labels`, BOM on the card. Board healer: `index.md: H17 compact-collection`, card `unreadable: no frontmatter`. Port: `index.md: H06 added-definition config.labels gains priority`. The board `index.md` differs after `--apply`.
2. H13 `restamp-keeps-extras-at-three-levels`, BOM on the board `index.md`. Board healer: card 2 gets H17. Port: card 2 gets H13 `"Sync" re-stamped from the area definition`. Card 2 differs after `--apply`.

## Proposal

The port moves to the board's healer. That healer wins by the repo rule, and it agrees with the app's loader, which rejects a marked file at load on purpose (`BoardLoader.readDocument`). A definition the app cannot load should not re-stamp cards.

- `Doc` raises `ParseError` when the raw bytes start with the mark. Every reader then treats the file as the board's healer does: `config_of` and `used_root_kinds` get nothing from it, and H20 counts a marked lane as unreadable, so each stack over 12 is left with the board healer's line `beside a lane whose frontmatter does not parse (<lane>)`.
- `heal_file` keeps the port's own skip line for the marked file (`starts with a UTF-8 byte-order mark ... left as written`). It is clearer than `unreadable: no frontmatter`, and it is the only difference left: text on one skip line, no bytes.
- Gone: `drop_bom`, `Doc.bom`, the mark put back in `Doc.text()`, and the `doc.bom` branch in `heal_stacks`.
- `main`: `the restamp names who healed` becomes `the record names who healed`.

A scratch copy of the port with only the `ParseError` line added writes the same bytes as the board's healer on both repros.

App-side, for the app board, not this card: the app's Swift heal (`Storage/BoardHeal.swift`) reads with `String(contentsOf:encoding:)`, which drops a leading BOM. So it reads through the mark and heals the file, unlike its own Python heal and its loader. Meanwhile the skill follows the Python heal.

## Files

- `skills/lanework/scripts/heal-board.py`: `Doc.__init__` refuses a marked file. `heal_file` gives the BOM skip line and records a marked lane as unreadable. `drop_bom`, `Doc.bom` and the `heal_stacks` BOM branch are removed. The docstring paragraph on the mark (the `Also listed as skip` sentence) says that a marked file is read as having no frontmatter, as the board's healer reads it, and adds nothing to the definitions or a stack. The `--apply` message says `record`.
- `tests/smoke.sh`: the cases in `sec_heal_board` named below.

## Verification

- Keep the marked-card H02 case (a skip line naming the mark, nothing written).
- Rewrite the two H20 cases with a marked lane. Done marked beside a 20/20 stack, and Proposed marked inside one: no H20 line, every lane file byte-identical, the `does not parse` skip naming the marked lane, in both `BOM_LOCALES`. Drop the `Approved 1` follow-up: it tests the read-through that goes away.
- New `heal_pair` cases, seeded with `hboard` and `hpcard` and then `bomify`: the H06 shape (marked card using `priority`, board `config` in block form) and the H13 shape (marked board `index.md` defining `area`, a card carrying a stale `area` entry). The files and the records must match the board's healer. The dry runs must match too, with the marked file's skip line set aside. Each case also asserts the port's own result when `PAIR` is unset.
- `heal-board.py --apply` with no `--model` prints `the record names who healed`.
- `tests/smoke.sh` passes.

## Done when

- Both repros give the same lines (bar the marked file's skip text), files and records from the port and from the board's healer at heal v10.
- `grep -n 'drop_bom\|\.bom' skills/lanework/scripts/heal-board.py` finds nothing.
- `grep -c 'restamp names who healed' skills/lanework/scripts/heal-board.py` is 0.
- The smoke cases above pass in both locales.

## Risks

- A board with any marked lane now has every stack over 12 left as written, not only a stack holding that lane. That is what the board's healer does, and the skip line says why.
- Commit `8a2a76c4` made every Python script read through a mark. This walks that back for the heal port only. `heal-descriptors.py`, the merge driver and `lib.sh` keep reading through, because no board script defines their behaviour.

## Recommendation

Build: the board's healer is the reference the port must match, and both repros show the port writing other bytes.

## Open calls

- ~~**Which reader the port follows for a marked file.** The board's script healer refuses it and the app's built-in heal reads through it, so the app's two healers disagree. Options: *Follow* (recommended): the port matches the board's script healer now, as proposed above. *Wait*: the card stays here until the app settles its own two healers, then the port matches the winner.~~ **ruled 2026-12-04: Wait. The card is held in Shaping until the app's two healers agree, then the port matches the winner.**
