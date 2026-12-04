---
schema: 1
kind: card
title: "Migrate skips a precomposed non-ASCII label it counted exactly, and the rules row for the skip omits a condition"
order: 16384
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T12:00:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:41:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T13:11:18Z
---
`migrate-asks.py` skips a comment over a precomposed non-ASCII label it counted exactly, and the `rules.md` row for that skip omits a condition.

## What is wrong

Two faults in one rule.

- `doubtful_label()` in `skills/migrate/scripts/migrate-asks.py` marks any non-ASCII label longer than 24 by this script's count as doubtful, because the old app counted graphemes. For a precomposed label the script's count is the grapheme count, so nothing is in doubt. Measured: a handle-led question with a 35-character `Résumé of the whole long discussion` line and two real options converted correctly before this branch and now skips. The skip is safe, since the file is untouched, but it is broader than needed.
- The skip in `convert()` needs a question reading and `len(options) + len(doubtful) >= 2`. The row in `skills/migrate/references/rules.md` ("read as a question, and an option-shaped line has a non-ASCII label over 24 by this script's count") leaves out the second condition. A single doubtful line with no options converts as a no-options ask and the line stays in the body. That is correct, since one option was never a choice, but the table says it skips.

## Proposal

- Count a label as doubtful only when its count can differ from the grapheme count: it holds a Cf, Sk or So code point or a regional indicator. Precomposed letters are counted exactly.
- Add the second condition to the `rules.md` row.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `doubtful_label()`.
- `skills/migrate/references/rules.md`: the row naming the skip.
- `tests/fixtures/migrate/`: a precomposed-label case that converts, and one with a single doubtful line and no options.

## Verification

`tests/smoke.sh --only migrate`: the Résumé case converts with two options, the existing doubtful case still skips, and the single-line case converts as a no-options ask.

## Done when

- A precomposed long label no longer causes a skip.
- The table row states both conditions.

## Risks

- Narrowing the trigger must not reopen the case the skip protects. Keep the existing doubtful fixture red if the narrowing is wrong.

## Source

A note from the review of [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c).
