---
schema: 1
kind: card
title: "The virama test in migrate's inexact() is dead code"
order: 2048
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T16:13:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T16:13:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The virama test in migrate's `inexact()` can never be the reason a label is called inexact, so it reads as a guard and guards nothing.

## What is there

`inexact()` in `skills/migrate/scripts/migrate-asks.py` tests `unicodedata.combining(c) == 9` beside its category list. Every code point with combining class 9 is of category M (checked over all code points with Python's tables: 0 exceptions), and `extends()` already accepts category M. The `label_conjunct_long` fixture therefore exercises the `extends()` arm, not this clause.

## Proposal

Remove the clause, or keep it and say in a comment that it is documentation of the virama case and is covered by `extends()`. Removing is the smaller reading.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `inexact()`.
- `README.md`: the sizes rows, if the counts move.

## Verification

`tests/smoke.sh --only migrate`: every fixture keeps its outcome, `label_conjunct_long` included.

## Done when

- `inexact()` holds no test that cannot fire, or the one it keeps is marked as documentation.
- The migrate section passes with no fixture changed.

## Risks

- A later narrowing of `extends()` would make the clause live again. Whoever narrows it should re-check the conjunct fixture.

## Source

A note from the review of [Migrate skips a precomposed non-ASCII label it counted exactly, and the rules row for the skip omits a condition](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b).
