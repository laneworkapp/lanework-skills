---
schema: 1
kind: card
title: "The lost-ask merge line says the later ask was kept when the later edit removed it"
order: 9216
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:52:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T23:52:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
When the later edit removed a question's `ask`, the merge comment still says the later ask was kept.

## What is wrong

- `skills/merge/scripts/lanework-merge.py`, the lost-ask line: the wording "kept the later ask" is fixed, so it is wrong when the later side has no `ask` at all.
- `tests/merge-case.sh`: `OURS` is assigned a second time with the same value in the equal-stamp block.

## Proposal

- Word the line by what the later side holds (an ask, or none), with a case in `tests/merge-case.sh`; drop the redundant assignment.

## Verification

- The new case red before, green after; `tests/smoke.sh --only merge`.

## Source

Notes from the review of [The merge comment for a lost question reads oddly, names no stamps, and equal stamps are unruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f3aa934a-2202-49ad-b947-765c683a5935).
