---
schema: 1
kind: card
title: "The merge may fail a board on retired keys it did not write"
order: 22528
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:55:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:57:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:27:38Z
---
## What is wrong

Not yet reproduced. The final validation step in `skills/merge/scripts/lanework-merge.py` looks as if it fails a whole board when any `DEPRECATED` line is already on it, including lines for retired keys the merge did not write. The guide says to leave such keys as written.

## Repro

To do: a throwaway repo with one card carrying `author:` and a both-sides edit of another card, then `merge-board.sh`. Expected if the fault is real: the pass reports failure on a line it did not cause.

## Files

- `skills/merge/scripts/lanework-merge.py`

## Done when

The fault is reproduced or ruled out. If real: the merge fails only on a `DEPRECATED` line its own writes introduced.

Found while shaping [487cca07](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d), which fixes the same rule in `move-card.sh` and `label-card.sh`.
