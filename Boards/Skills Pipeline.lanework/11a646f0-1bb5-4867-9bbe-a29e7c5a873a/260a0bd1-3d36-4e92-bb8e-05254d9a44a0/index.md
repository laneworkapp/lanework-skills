---
schema: 1
kind: card
title: "Migrate joins 31 spacing marks the old app counted as characters of their own"
order: 3072
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T16:13:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T16:13:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Migrate treats 31 spacing marks as joining the character before them, where the old app drew them as characters of their own, so a question can convert with one answer button fewer than it had.

## What is wrong

`extends()` in `skills/migrate/scripts/migrate-asks.py` accepts every code point of Unicode category M. Swift's `String.count`, which the old app used, does not join 31 of the category Mc code points to the character before: U+102B, U+102C, U+1038, U+1062 to U+1064, U+1067 to U+106D, U+1083, U+1087 to U+108C, U+108F, U+109A to U+109C, U+1A61, U+1A63, U+1A64, U+AA7B, U+AA7D, U+11720 and U+11721 (Myanmar, Tai Tham and others outside Unicode's SpacingMark). The list comes from a scan of every code point, Swift's count of `A` + c + `b` against `label_len`.

- Measured on a throwaway board: `@anyone Pick?` over `- A` + U+102B `: first`, `- B: second`, `- C: third` converts with 2 options. Swift counts `A` + U+102B as 2 characters with an ASCII first, so the old app drew 3 buttons.
- `label_len` undercounts the same 31, so a label the old app counted as 25 can be read as 24 and taken as an option.
- The category M test was there before `extends()` was written (reasoned from the earlier `joins_first`, not run on it). The docstring now says the ranges are exact "as Swift applies them", which these 31 contradict.

## Proposal

- Drop the 31 code points from what `extends()` accepts.
- Add a fixture, for example `label_myanmar_aa`: `A` + U+102B as the first label with B and C, converting with 3 options.
- Extend the joiner bullet in `skills/migrate/references/rules.md` in place if its wording names category M as a whole.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `extends()` and its docstring.
- `skills/migrate/references/rules.md`: the joiner bullet.
- `tests/fixtures/migrate/`: one new fixture folder.
- `README.md`: the sizes rows, if the counts move.

## Verification

`tests/smoke.sh --only migrate` with the new fixture: it must fail on the unchanged script and pass after. Every older fixture keeps its outcome.

## Done when

- A first label of `A` + U+102B converts as an option, and the new fixture is red before and green after.
- No older migrate fixture changes outcome.

## Risks

- Python's Unicode tables and Swift's differ by version. The list is from one measured scan and may need re-measuring on a newer Swift.

## Source

A note from the review of [The migrate joiner test misses grapheme extenders that are not combining marks](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8).
