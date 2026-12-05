---
schema: 1
kind: card
title: "A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board"
order: 10240
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:55:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T00:55:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Four leftovers from making a duplicated `title`, `cite-as` or `order` read from its last occurrence.

## What is wrong

- `skills/lanework/scripts/lib.sh` `fm_value` and `fm_last` do not see a key on a line ending in a carriage return: `arm-pass.sh` sorts such a card last while `read-board.sh` sorts it by its value.
- `cite_of` and `card_ref` in `lib.sh` still take the first `cite-as` when the key is written twice, where `read-board.sh` now takes the last.
- `fm_title` matches only `title:` written exactly so: `title : B` is read by `read-board.sh` and missed by the shell readers.
- `tests/smoke.sh` `sec_arm_pass`: the new case edits the template's `order: 4096` line by its value, so a template change breaks the case for the wrong reason.

## Proposal

- Strip a trailing carriage return in the two readers; give `cite_of` the last-occurrence read; decide `title :` against what the app reads; make the case set its own order line.

## Verification

- A case per shape, red before and green after; `tests/smoke.sh --only arm_pass,cite_as,founding`.

## Source

Notes from the review of [read-board reads a duplicated title or order first-wins where the app reads last](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4ff97f06-8be4-4283-8009-db6fe939e588).
