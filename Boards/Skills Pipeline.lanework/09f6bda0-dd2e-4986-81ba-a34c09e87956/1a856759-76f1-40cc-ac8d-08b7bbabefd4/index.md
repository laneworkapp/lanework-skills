---
schema: 1
kind: card
title: "The virama test in migrate's inexact() is dead code"
order: 25600
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T16:13:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:44:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:14:29Z
---
The virama test in migrate's `inexact()` can never be the reason a label is called inexact, so it reads as a guard and guards nothing.

## What is wrong

`inexact()` in `skills/migrate/scripts/migrate-asks.py` tests `unicodedata.combining(c) == 9` beside its category list. Every code point of combining class 9 is category M, and `extends()` accepts category M except `NOT_SPACING_MARKS`, which holds none of them. So every code point the clause matches, `extends()` matches too, and the clause adds nothing. Checked over all code points: 69 of class 9 on Python 3.14 (Unicode 16), 61 on the system Python 3.9 (Unicode 13), all category M, none outside `extends()`. The `label_conjunct_long` fixture takes the `extends()` arm.

## Proposal

Remove the clause. Keep the virama in the docstring, named as a case `extends()` covers. Behavior is unchanged.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `inexact()` and its docstring.

`skills/migrate/references/rules.md` row 29 stays true: a virama groups with its neighbour through `extends()`. No `.md` word count moves, so `tests/check-sizes.sh` has no row to update.

## Verification

- Fail before: none. The clause is dead, so the check is that nothing changes.
- Pass after: `tests/smoke.sh --only migrate` with no file under `tests/fixtures/migrate/` changed. `label_conjunct_long` still skips with "may have counted differently".

## Done when

- `inexact()` has no clause that cannot fire, and its docstring names the virama under `extends()`.
- The migrate section passes with no fixture changed.

## Risks

- If `extends()` narrows later, a virama can fall out of the test and nothing else catches it. Whoever narrows it re-checks `label_conjunct_long`.

## Overlap and order

- [migrate-asks refusal leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399) (Ideas) edits the same script in other functions. Land the two on one branch, or this one first.
- The five fixes in flight (fix-heal-bom, fix-label-read, fix-restamp, fix-side-note, fix-utf8) leave `skills/migrate/` as main has it. Nothing here depends on them.

## Open calls

None.

## Recommendation

Build: one worker, one commit (counsel: haiku tier, standard review).

## Source

A note from the review of [Migrate skips a precomposed non-ASCII label it counted exactly, and the rules row for the skip omits a condition](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b).
