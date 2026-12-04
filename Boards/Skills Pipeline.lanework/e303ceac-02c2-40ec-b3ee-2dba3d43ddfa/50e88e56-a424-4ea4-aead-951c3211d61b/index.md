---
schema: 1
kind: card
title: "Migrate skips a precomposed non-ASCII label it counted exactly, and the rules row for the skip omits a condition"
order: 169984
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T12:00:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:14:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`migrate-asks.py` skips a comment over a non-ASCII label only when its own count of that label can really differ from the old app's grapheme count, and the `rules.md` row for the skip states both of its conditions.

## What is wrong

Two faults in one rule.

- `doubtful_label()` in `skills/migrate/scripts/migrate-asks.py` marks any non-ASCII label longer than 24 by this script's count as doubtful, because the old app counted graphemes. For a precomposed label the script's count is the grapheme count, so nothing is in doubt. Repro, on a throwaway board made with `lanework/scripts/found-board.sh` (one card, one comment):

  ```
  @anyone Pick?
  - Résumé of the whole long discussion: first
  - B: second
  - C: third
  ```

  The first label is 35 characters, so the old app saw no option on that line and drew two (B and C). `migrate-asks.py <board> --dry-run` prints `skip ...: an option label the old app may have counted differently`, and with the label cut under 25 characters it converts. The skip is safe, since the file is untouched, but it is broader than needed.
- The skip in `convert()` needs a question reading and `len(options) + len(doubtful) >= 2`. The row in `skills/migrate/references/rules.md` ("read as a question, and an option-shaped line has a non-ASCII label over 24 by this script's count") leaves out the second condition. Measured: a lone doubtful line with no other option (`@anyone Pick?` over one `A` plus 25 emoji line) converts as a no-options ask and the line stays in the body. That is correct, since one option was never a choice, but the table says it skips.

The card's proposed trigger is also too narrow. It names Cf, Sk, So and regional indicators (which are So already). Measured with Swift's `String.count`: a Hangul jamo sequence of three code points is one Character, `A` followed by a Devanagari consonant, virama and consonant counts 2 where this script counts 3, Thai and Lao sara am and U+FF9E, U+FF9F join the letter before them, and a Cf prepend character joins the next one. None is in Cf, Sk or So except the prepend. A label built from those would be treated as exact and could be miscounted.

## Proposal

- `doubtful_label()` also requires a new helper, `inexact(label)`: true when a non-ASCII code point is in category Cc, Cf, Co, Cs, Cn, Sk or So, is a virama (`unicodedata.combining(c) == 9`), is in a Hangul jamo block (U+1100 to U+11FF, U+A960 to U+A97F, U+D7B0 to U+D7FF), is one of the 14 prepend letters of category Lo that join the character after them (U+0D4E, U+111C2, U+111C3, U+113D1, U+1193F, U+11941, U+11A84 to U+11A89, U+11D46, U+11F02; added 2026-12-04 from the review, measured with Swift), or is one of the extenders `extends()` accepts (from [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8)) that `label_len()` now discounts. Anything else, precomposed letters and digits included, is counted exactly, so a long precomposed label is simply not an option, as in the old app.
- The `rules.md` row says: read as a question, at least two option-shaped lines count (options plus doubtful ones), and one of the doubtful labels is non-ASCII, over 24 by this script's count, and holds a character that groups with a neighbour (so the count may differ). A single such line with no option converts as a no-options ask.
- Built in one pass with the joiner card: they edit the same functions and share `extends()`.

## Files

- `skills/migrate/scripts/migrate-asks.py`: new `inexact()`; `doubtful_label()` calls it.
- `skills/migrate/references/rules.md`: the row naming the skip.
- `README.md`: the § Sizes rows for `migrate`'s `rules.md` and the `migrate` total, re-measured (one pass with the joiner card, so one edit).
- `tests/fixtures/migrate/label_precomposed_long/`: the repro above; converts with B and C, the Résumé line stays in the body.
- `tests/fixtures/migrate/label_one_doubtful/`: a lone doubtful line; converts as a no-options ask, the line stays.
- `tests/fixtures/migrate/label_hangul_long/`, `label_conjunct_long/`, `label_flags_long/`: each a doubtful label over 24 plus one real option, with a `skip` file holding `may have counted differently`; they must keep skipping. `label_zwj` already covers the Cf and So case. `label_prepend_long/` (added 2026-12-04): `A` followed by twelve pairs of U+0D4E and U+0D15, plus two real options, with the same `skip` file; it must skip.

## Verification

`tests/smoke.sh --only migrate`; the fixture loops pick up the new folders.

- Fail before: `label_precomposed_long` stops at "not its after.md" (main skips). Measured outside the repo on a scratch board with the existing 50 fixtures and these 6: on main exactly that one differs; `label_one_doubtful` and the three skip fixtures already pass, as controls that the narrowing must not break.
- Pass after: the same run with a prototype of the change matches all 56 except `label_zwj`, whose skip reason becomes `ask-label-invalid` through the joiner card's `label_len()` change (that card edits its `skip` file).
- `tests/check-sizes.sh`.

## Done when

- A precomposed long label no longer causes a skip; the comment converts with the options that remain.
- The three skip fixtures and `label_zwj` still skip, file untouched.
- The `rules.md` row states both conditions.

## Risks

- Narrowing the trigger must not reopen the case the skip protects. The three skip fixtures are the guard; add a fixture for any further class found.
- The list in `inexact()` is the classes measured today; a new Unicode cluster rule would not be on it. The default of the old test was to skip on any non-ASCII; the new one skips only on a listed class.

## Recommendation

Fold into [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8): same three functions, one shared helper, one README size update, and one fixer should do both in one pass.

## Source

A note from the review of [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c).
