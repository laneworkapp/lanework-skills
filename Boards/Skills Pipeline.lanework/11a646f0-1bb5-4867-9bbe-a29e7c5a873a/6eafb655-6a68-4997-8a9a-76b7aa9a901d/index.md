---
schema: 1
kind: card
title: "Merge: a plain file where a folder is needed leaves a re-homed card half placed"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T00:46:17Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T00:46:17Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
When the merge pass moves a card out of a deleted lane and a plain file sits where a folder is needed on the way to its new place (for example a file named `comments` in the trashed card folder), the move stops partway and the card is left half placed.

## What happens

- Not measured yet: reported by the fixer on [29c878e8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29c878e8-5eb8-46a6-b116-1e7c2c7267b3) as the one case its round 3 left open, read off the code.
- `place_gone` in `skills/merge/scripts/lanework-merge.py` calls `os.makedirs` for each file it moves. A plain file on that path makes it raise.
- The report then says "Not re-homed" with the error text, relative to the repo. Files already moved stay moved, with no restamp and no merge comment.
- The sibling case, a folder where a file is expected, is handled: both are kept and named.

## Likely fix

Treat a non-folder on the destination path like a differing file: keep both, name the file in the report on every run, and place the rest of the card whole.

## Verified by

- A new `collide` row in `tests/merge-case.sh` mode `laneadd`: fails before, passes after.
- `tests/smoke.sh --only merge,label_kinds` passing.

## Done when

- With a plain file named `comments` at the destination, the card is restamped with one merge comment, nothing is lost, and the report names the blocked file.
- A second run changes nothing and names it again.
