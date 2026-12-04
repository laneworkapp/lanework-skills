---
schema: 1
kind: card
title: "The merge fails a board when each side adds a different kindless label to one card"
order: 6144
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T22:35:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T22:35:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The merge fails a board when each side adds a different kindless label entry to the same card: the check that guards retired keys counts entries with a max rule, and two honest additions exceed it.

## What is wrong

- `skills/merge/scripts/lanework-merge.py`, the retired-key count check added for retired keys: it allows at most the larger of the two sides' counts after the merge. Ours adds one kindless label entry, theirs adds another, the merged card holds both, and the count is above either side's, so the merge fails on a card nobody broke.
- A three-way count fits: after may not exceed ours + theirs − base.

## Proposal

- `lanework-merge.py`: replace the max rule with the three-way count.
- `tests/merge-case.sh`: a case where each side adds a different kindless entry (fails today), and a multiset case (the same entry twice on one side).
- Two test gaps from the same review: the `moved` mode cannot catch a wrong lane segment in a path, and a failing `git archive` is silent (safe, but unreported).

## Verification

- The new case red before, green after; `tests/smoke.sh --only merge`.

## Source

A note from the review of [The merge may fail a board on retired keys it did not write](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d8b23f7-5822-42c1-83cd-1953fbddd775).
