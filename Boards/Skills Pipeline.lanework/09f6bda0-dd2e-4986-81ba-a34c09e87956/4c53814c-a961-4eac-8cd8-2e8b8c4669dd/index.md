---
schema: 1
kind: card
title: "read-board breaks order ties by title, not by folder name"
order: 6144
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:48Z
---
This card makes `read-board.sh` break `order` ties by folder name, as the guide, the app and `arm-pass.sh` already do.

## What is wrong

`read-board.sh` pipes `order<TAB>title<TAB>id` into `sort -n`, so lanes and cards with equal `order` sort by title. `skills/lanework/references/reading.md` and the guide say ties go by folder name. The app does that (`Ranks.sortedForDisplay` in the app's `Storage/Ranks.swift`: equal `order`, then folder name), and so does `arm-pass.sh`, whose `sort -n` key ends in the path.

Repro on a throwaway board: two cards in Ideas at `order: 1024`, folder `aaaaaaaa…` titled `Zebra` and folder `bbbbbbbb…` titled `Apple`. `read-board.sh` prints `Apple [bbbbbbbb]` first. `arm-pass.sh` and the app put `aaaaaaaa` first. The audit saw 413 of 1131 positions differ in one real Done lane.

## Proposal

Fix it inside the one-pass rewrite on [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), whose sort key is (missing order last, order, folder name) for lanes and cards alike. No change to `arm-pass.sh` or `reading.md`: both already state or use folder name.

## Files

- `skills/lanework/scripts/read-board.sh`: the sort key, in the rewrite.
- `tests/smoke.sh`: the tie cases.

## Verification

Smoke: two tied cards whose title order is the reverse of their folder order print in folder order, and `arm-pass.sh` lists them in the same order. Two tied lanes print in folder order. Scratch run: the repro above prints `aaaaaaaa` first.

## Done when

`read-board.sh` and `arm-pass.sh` give the same order for a lane with tied orders, folder name first to last, and smoke has the case.

## Risks

Agents used to the title order on a tied lane see a different top card. That is the order the app shows, so the read now matches the screen.

## Recommendation

Merge into [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f): the fix is one sort key in the same rewrite, and building it apart would touch the same lines twice.
