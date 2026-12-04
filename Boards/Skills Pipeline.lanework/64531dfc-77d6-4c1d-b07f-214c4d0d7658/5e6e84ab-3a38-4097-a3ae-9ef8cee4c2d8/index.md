---
schema: 1
kind: card
title: "The migrate joiner test misses grapheme extenders that are not combining marks, so some labels convert with the wrong option count"
order: 15360
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T12:00:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:41:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T13:11:21Z
---
`migrate-asks.py` miscounts options when a label's second character is a grapheme extender that is not a combining mark, and the new key check cannot catch it.

## What is wrong

`joins_first()` in `skills/migrate/scripts/migrate-asks.py` decides whether a label's second code point joins its first into one grapheme, which the old app saw as a non-ASCII first character. It tests Unicode category M, U+200C, U+200D and the emoji modifiers U+1F3FB to U+1F3FF. It misses other grapheme extenders: tag characters U+E0020 to U+E007F (category Cf), halfwidth voiced marks U+FF9E and U+FF9F (Lm), and spacing letters such as U+0E33 (Lo). `label_len()` has the same gap, since it only discounts category M.

Measured: the line `@anyone Pick?` followed by `- A` plus U+E0041 plus `: tagged`, `- B: two` and `- C: three` converts with three options. The old app drew two, because it saw a non-ASCII first character on the first line. The key written is well formed, so the `ask_problems` check added on this branch passes it. The card that added the check says any leftover mismatch becomes a skip. That does not hold for this class.

## Proposal

Extend the test to the missing ranges. Alternatively, treat any label whose second code point is non-ASCII and not a letter or digit as doubtful, so the board is left untouched and the skip line asks for a hand fix. Use the same rule in `label_len()`.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `joins_first()`, `label_len()`.
- `tests/fixtures/migrate/`: one new case folder (`before.md`, `after.md`, `skip`).

## Verification

Run `tests/smoke.sh --only migrate` with a fixture holding the tag-character label above. It must leave the file byte for byte and print a skip line. The existing 50 fixtures keep their results.

## Done when

- A label whose second code point is a tag character, U+FF9E, U+FF9F or U+0E33 no longer converts as a plain option.
- The new fixture is red before the change and green after.

## Risks

- The wide rule skips more comments; prefer the exact ranges.

## Source

A note from the review of [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c).
