---
schema: 1
title: capture and use lane icon configurations (glyph and color) for pipeline boards from this board
order: 1024
created: {at: 2026-11-30T12:01:25Z}
kind: card
labels: [{text: lanework, kind: {type: skill, text: Skill}}]
modified: {at: 2026-11-30T12:04:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-30T12:34:51Z
---
New pipeline boards get the lane icons and tints the owner set on this board, in place of the mostly untinted set the skill founds today.

## What this board has (read from the lane files, 2026-11-30)

| lane | icon on this board | template today |
|---|---|---|
| Ideas | `{glyph: lightbulb, color: smokey-tangerine}` | `{glyph: lightbulb}` |
| Issues | `{glyph: exclamationmark.triangle, color: carnation}` | the same |
| Tasks | `{glyph: checklist, color: rich-lime}` | `{glyph: checklist}` |
| Shaping | `{glyph: pencil.and.ruler, color: rich-indigo}` | `{glyph: pencil.and.ruler}` |
| Proposed | `{glyph: hand.raised, color: rich-grapefruit}` | `{glyph: hand.raised, color: smokey-tangerine}` |
| Approved | `{glyph: checkmark.seal, color: fern}` | `{glyph: checkmark.seal}` |
| Active | `{glyph: hammer, color: carnation}` | `{glyph: hammer}` |
| Done | `{glyph: checkmark.circle, color: "#FFFFFFD8"}` | `{glyph: checkmark.circle}` |

The glyphs already match. Only the tints differ. Proposed parked is a lane of this board alone and is not in the template.

## The change

- `skills/lanework/templates/pipeline-lanes.md`: the icon column takes the eight mappings above.
- `skills/lanework/references/writes.md` § Icons, colors and the header line of `pipeline-lanes.md` both say a tint goes only where it says what the glyph cannot. That rule stays for icons an agent picks; the line gains that the lane templates carry the owner palette as written.
- Nothing else changes: `found-board.sh` already writes the icon cell as given.

## What it touches

- `skills/lanework/templates/pipeline-lanes.md`
- `skills/lanework/references/writes.md`
- `tests/smoke.sh`, `founding` section (it asserts the Ideas and Issues icons today)
- `README.md` Sizes rows if a word count moves

## Verified by

- Smoke `founding`: a founded pipeline board has the eight icon lines above, each compared whole; the board validates against the schema.
- `tests/smoke.sh --only founding,static,heal_board,plan,discovery`, then the full smoke.

## Done when

- A pipeline board founded by `found-board.sh` shows the eight icons with the tints in the table.
- A design loop, datapoint, discovery or plan board is founded exactly as before.

## Not included

- **Boards that already exist** keep the icons they have. No script rewrites a lane icon: the owner may have set it by hand, as here. A repair for older boards would be its own card.
- **Other board kinds** (design loop, datapoint, discovery, plan): the title names pipeline boards.
- **Lane width, presentation and stack** set on this board: layout, not icons.

## Decided

Ruled by the owner on this card, 2026-11-30: the Done tint is white, `#FFFFFFD8`, as on this board. Not taken: untinted, or `fern`.
