---
schema: 1
kind: card
title: "read-board prints a block-scalar title with its indicator"
order: 2048
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T07:49:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T07:49:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Print a block-scalar title the way the app reads it, without its indicator.

## What is wrong

A card whose frontmatter title is a block scalar prints with the indicator in the line `read-board.sh` produces: `title: |` over two lines prints `| literal one literal two`, and `title: >` prints `> folded one folded two`. The earlier script printed just `|` and `>`. Neither is what the app shows, which is the text.

The title reader is in `skills/lanework/scripts/read-board.sh` (`title_of` at line 75, reading through `heal-board.py`'s parser). The shape is rare, and the heal's title rule does not state what it does with it.

## Proposal

Read a block scalar's body as the title: for `|` keep the lines joined by a space after the whitespace collapse, for `>` fold as YAML does, and drop the indicator. A title that cannot be read still falls back to the line read.

## Files

- `skills/lanework/scripts/read-board.sh`: `title_of` and the block read.
- `tests/smoke.sh`: the read-board section, a card with a literal and one with a folded title.

## Verification

Throwaway board with both shapes: the printed lines show the text only, one line each.

## Done when

- A literal and a folded title print their text with no indicator.
- No other title shape prints differently.

## Risks

- Small value if the heal ends up rewriting these titles; it matters for boards the heal has not touched.

## Source

A note from the review of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) and [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4).
