---
schema: 1
kind: card
title: "Merge: a card added to a lane the other side removed stays hidden, and the report still says validates"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-28T20:07:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T20:07:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
After a merge where one side removed a whole lane, the removed lane's folder can still be left on disk with no `index.md`, holding a card or file the pass never looks at, and the report says "validates".

## What happens

Measured by the reviewer of [0a7eecc5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0a7eecc5-0441-4ab5-b379-5cb971c592c3), on throwaway repos. Both were there before that card's fix and are outside its scope, which covered conflicted cards only.

| case | result |
|---|---|
| one side removes the lane, the other side adds and commits a new card in it | no conflict, so git keeps the card and the pass never sees it. The card sits in a lane folder with no `index.md`. The app hides it |
| one side removes the lane, and an untracked file sits directly in the lane's folder | the folder is kept, correctly. The pass does not name it |

In both the validator shows `index-less identity folders 1`, and the pass reports "validates" and exits 0.

A third, smaller case from the same review: when the pass sends a card to `.trash/<card>` and an untracked `index.md` already sits at that path, the pass overwrites it. `restore_deleted` never overwrites an existing file; `process_card` does. Only a hand-made file can be there.

## To decide when shaping

- Whether the pass should place a card that merged cleanly into a removed lane, by the same rule as a conflicted one (other live place, else the trash).
- Whether the report should name any lane folder left without an `index.md`, and whether that is exit 0 or 1.
- Whether `process_card` should refuse to overwrite an existing file in a `.trash/<card>` no tree holds.
