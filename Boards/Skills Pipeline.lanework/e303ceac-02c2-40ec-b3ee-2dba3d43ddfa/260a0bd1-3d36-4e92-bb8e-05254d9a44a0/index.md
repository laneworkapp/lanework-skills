---
schema: 1
kind: card
title: "Migrate joins 31 spacing marks the old app counted as characters of their own"
order: 203776
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T16:13:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Migrate counts 31 spacing marks as characters of their own, as the old app drew them, so a question with such a label converts with the same answer buttons it had.

## What is wrong

`extends()` in `skills/migrate/scripts/migrate-asks.py` accepts every code point of Unicode category M. Swift's `String.count`, which the old app used, does not join 31 of the category Mc code points to the character before: U+102B, U+102C, U+1038, U+1062 to U+1064, U+1067 to U+106D, U+1083, U+1087 to U+108C, U+108F, U+109A to U+109C, U+1A61, U+1A63, U+1A64, U+AA7B, U+AA7D, U+11720 and U+11721 (Myanmar, Tai Tham and others). They are the exception list of the SpacingMark rule in Unicode's UAX #29 (inherited from the counsel check). The docstring says the ranges are exact "as Swift applies them", which these 31 contradict.

Two effects, both measured on the script as it is, by calling `convert()` on a comment body:

- First label. `@anyone Pick?` over `- A` + U+102B `: first`, `- B: second`, `- C: third` converts with 2 options and leaves the first line in the body. The old app drew 3 buttons.
- Label length. With a first label of 24 ASCII letters plus U+102B, which the old app counted as 25 and so did not take as an option, `label_len` says 24. The key rule counts code points, finds 25 and refuses, so the whole comment is skipped with `the key would be malformed (ask-label-invalid): fix by hand`.

Repro: put either body in a comment on a throwaway board and run `migrate-asks.py <board> --dry-run`.

Scan, rerun during shaping: every code point from U+0080, `A` + c + `b` counted by Swift 6.4.2 and by `label_len` on Python 3.14 (Unicode 16 tables), 1,111,936 lines. The script joins and Swift does not: exactly these 31. Swift joins and the script does not: 69, of which 42 are unassigned in Python's tables (marks added in Unicode 17) and 27 are prepend characters, which join the character after them and are already handled by `inexact()`.

## Proposal

- Keep the category M test in `extends()` and subtract one named constant holding the 31 code points. Its comment and the docstring cite the UAX #29 SpacingMark exceptions.
- `label_len`, `joins_first` and `inexact` all call `extends()`, so the 31 leave all three together. They then count as characters of their own, exactly. A label that is too long because of one is plain "no option", not a doubtful skip.
- `references/rules.md`: the joiner bullet gains the exception in place, since "a combining mark" reads as covering these. The known-differences bullet gains one clause: marks added after the Python build's Unicode tables are not joined.

Routes rejected: a frozen table of every code point Swift joins is some hundreds of ranges for a case no real board has shown, and the old app's tables moved with the OS. The 42 unassigned code points are table-version drift, a different cause, so they stay out of the code. The prepend and doubtful rules are not touched.

## Files

- `skills/migrate/scripts/migrate-asks.py`: the new constant, `extends()` and its docstring.
- `skills/migrate/references/rules.md`: the joiner bullet and the known-differences bullet.
- `tests/fixtures/migrate/label_myanmar_aa/`: new, `before.md` and `after.md`, for the first-label path.
- `tests/fixtures/migrate/label_myanmar_long/`: new, `before.md` and `after.md`, for the count path.
- `README.md`: the `migrate` rows of § Sizes, to `wc -w` (`tests/check-sizes.sh`).
- `docs/skills/migrate.md` and `docs/scripts/migrate.md`: read against the change. Neither describes the joining rule today, so no edit is expected.

## Verification

Fixtures first, shown red on the unchanged script, then the script. Both run in `sec_migrate`, which picks up every folder under `tests/fixtures/migrate/`.

- `label_myanmar_aa`: `A` + U+102B beside B and C. Red before (2 options, the first line stays in the body), green after (3 options).
- `label_myanmar_long`: 24 ASCII letters plus U+102B beside B and C. Red before (the comment is left as it was, skipped as malformed), green after (2 options, the long line stays, no skip line).
- Every older migrate fixture keeps its outcome, `label_lead_mark`, `label_marks_long` and `label_sara_am` included. Measured during shaping on a scratch copy with the 31 subtracted: all 59 fixtures gave the same result as the current script, and both new bodies gave the results above.
- `tests/smoke.sh --only migrate`, then the full run.
- The scan rerun after the change: no code point the script joins that Swift does not. The closing comment quotes it.

## Done when

- A first label of `A` + U+102B converts as an option.
- A 25-character label ending in U+102B is no option and the comment converts with the others.
- Both new fixtures were red before and are green after; no older migrate fixture changes outcome.
- The scan shows no code point joined by the script and not by Swift.
- `tests/check-sizes.sh` passes.

## Risks

- A label holding one of the 31 is no longer "doubtful": if it is over 24 characters, the script says nothing and treats the line as text. That follows the old app's count, which these code points do not make uncertain.
- The list is a fact of the standard, but Python's and Swift's tables differ by version. A newer Swift or Python needs the scan rerun.
- [migrate-asks refusal leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-c2c7-4883-8dce-0d4e57c86e7f) in Ideas also edits `migrate-asks.py`, in the refusal path. No fold.

## Recommendation

Build: one predicate changes, no write path does, and both effects have a fixture that fails today.

## Source

A note from the review of [The migrate joiner test misses grapheme extenders that are not combining marks](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8).
