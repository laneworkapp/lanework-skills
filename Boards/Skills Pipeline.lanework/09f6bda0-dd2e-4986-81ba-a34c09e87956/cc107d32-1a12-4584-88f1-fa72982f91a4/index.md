---
schema: 1
kind: card
title: "read-board truncates a folded title and prints a wrong id for a title with a tab"
order: 7168
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:52Z
---
This card makes `read-board.sh` print a folded title whole and keep the right id for a title that holds a tab.

## What is wrong

`title_of` reads one line through `fm_value`, so a title folded over two lines prints only its first line. The guide notes some tools emit that shape, and several real boards carry it. The `IFS=$'\t' read` loop then splits a title that holds a tab, so the id column is wrong.

Repro on a throwaway board: a card with `title: long text, folded over` and the continuation `  a second line` prints `long text, folded over`. A card titled `"tab<TAB>inside"` prints `tab  [inside^Ic]` in place of its id.

## Proposal

Fix it inside the one-pass rewrite on [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f): titles come from `heal-board.py`'s parser, which joins folded lines, and every whitespace run is collapsed to one space before printing, so no tab or line break reaches the output. `fm_value` in `skills/lanework/scripts/lib.sh` stays as it is: it is the one-line scalar reader for every other script, and a multi-line reader there is a wider change than this card.

## Files

- `skills/lanework/scripts/read-board.sh`: titles and `cite-as` through the parser, flattened, in the rewrite.
- `tests/smoke.sh`: the two title cases.

## Verification

Smoke: a folded title prints whole on one line, and a tabbed title prints with a space and its correct 8-character id. Scratch run: the repro above prints `long text, folded over a second line  [dddddddd]` and `tab inside  [cccccccc]`.

## Done when

A folded title prints whole on one line, a tab in a title cannot shift the id column, and smoke covers both.

## Risks

`arm-pass.sh` and other scripts still read titles one line at a time, and a tab in a title shifts `arm-pass.sh`'s tab-separated fields (seen in the scratch run). Out of scope here, and worth its own Issues card.

## Recommendation

Merge into [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f): the parser that rewrite uses fixes both faults for free.
