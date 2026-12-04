---
schema: 1
kind: card
title: "read-board prints a block-scalar title with its indicator"
order: 11264
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T07:49:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:10:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Drop this card: a block-scalar title is outside the dialect the app writes and the validator accepts, so there is no app reading to match, and the indicator in the read is the right sign of damage.

## What is wrong

Measured on a throwaway board: a card with `title: |` over two lines prints `| literal one literal two` in `read-board.sh`, and `title: >` prints `> folded one folded two`. That is what `heal-board.py`'s parser returns for the value (`title_of` prints it flattened to one line). The claim that the earlier script printed just `|` and `>` is consistent with `fm_value` and was not rechecked, since that script is gone from main.

The card's premise is that the app shows the text. That could not be confirmed, and the evidence in this repo points the other way:

- The validator refuses both cards with "unparseable-yaml: a block scalar is outside the dialect this script reads". Its header names the dialect as the one the app writes: plain, single- and double-quoted scalars, flow and block mappings and sequences, plain-scalar line folding, and no block scalar.
- The heal's title rule (H01 in HEAL.md and `heal_title`) skips such a title as "not a scalar: fix by hand", so the board's healer treats it as damage the owner repairs, not as a shape to read.
- The approved card [aa1e1431](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979) lists the block-scalar title under "Not covered" for the same reason: no valid board carries one.

## Proposal

No change. Leave the indicator in the printed title: it shows the reader a title the validator and the heal both flag, which a decoded text would hide. The card [cf082d44](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc) (`scalar_text`) reads one line and prints `|` for such a title, so the bash readers and `read-board.sh` already differ on a shape no valid board has; that does not need a rule.

## Files

None. No file under `skills/`, `tests/` or the repo root changes.

## Verification

The repro above, on a throwaway board from `mktemp -d`, stays as measured; the validator's refusal is the check that the shape is out of the dialect.

## Done when

- The card is closed as a drop, with this reasoning on its thread.

## Risks

- If the owner knows the app does read a block-scalar title as its text, the premise changes: the shape would then be valid, the validator and the H01 skip would be wrong first, and a read-board change would belong with fixes to both. That is a change to the app's schema, not to this card.

## Recommendation

Drop: no valid board carries a block-scalar title, the app's dialect has none, and printing the indicator is the useful signal.

## Source

A note from the review of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) and [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4).
