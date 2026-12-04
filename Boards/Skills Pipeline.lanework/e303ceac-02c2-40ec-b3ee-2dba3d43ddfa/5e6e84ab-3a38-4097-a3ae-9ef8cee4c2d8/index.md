---
schema: 1
kind: card
title: "The migrate joiner test misses grapheme extenders that are not combining marks, so some labels convert with the wrong option count"
order: 168960
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T12:00:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:14:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`migrate-asks.py` reads a label whose second code point is any grapheme extender as the old app did, so a tagged or half-width-marked first letter is no longer counted as an option.

## What is wrong

`joins_first()` in `skills/migrate/scripts/migrate-asks.py` decides whether a label's second code point joins its first into one grapheme, which the old app saw as a non-ASCII first character and so no option. It tests Unicode category M, U+200C, U+200D and the emoji modifiers U+1F3FB to U+1F3FF. It misses the other code points that cluster with the character before them: the tag characters U+E0020 to U+E007F (category Cf), the half-width voiced marks U+FF9E and U+FF9F (Lm), and Thai and Lao sara am, U+0E33 and U+0EB3 (Lo). The card first named U+0E33 only; U+0EB3 is the same class. `label_len()` has the same gap, since it only discounts category M.

Measured with Swift's `String.count` on this machine: `A` followed by any one of U+E0041, U+FF9E, U+0E33, U+0EB3, U+200C, U+200D, U+1F3FB or U+0301 is one Character, so the old app saw a non-ASCII first character for each.

Repro, on a throwaway board made with `lanework/scripts/found-board.sh` (one card in Ideas, one comment on it, the comment body below, `tag` standing for U+E0041):

```
@anyone Pick?
- A<tag>: tagged
- B: two
- C: three
```

`migrate-asks.py <board> --dry-run` prints `ask with 3 options for anyone`. The old app drew two (B and C), because the first line's first character was not ASCII. The key written is well formed, so the `ask_problems` check passes it, and the card that added the check says a leftover mismatch becomes a skip. That does not hold for this class. U+FF9E and U+0E33 in place of the tag character give the same three options.

`label_len()` matters less than it looks. It overcounts a label that carries these characters, so such a label near 24 is read as too long. The key's own limit counts code points, so the comment is skipped either way and only the reason on the skip line differs.

## Proposal

- One helper, `extends(c)`, true for category M, U+200C, U+200D, U+FF9E, U+FF9F, U+0E33, U+0EB3, U+1F3FB to U+1F3FF and U+E0020 to U+E007F. `joins_first()` tests the label's second code point with it and `label_len()` discounts every code point it accepts. Exact ranges, not a wide rule such as "any non-letter second character", which would also skip ordinary labels like `A-b` or `A.b`.
- A label that now joins is no option, exactly as `label_lead_mark` already behaves: the comment converts with the options that remain (here B and C) and the tagged line stays in the body.
- The helper is the same one the next card needs for its test of which labels the script counts exactly, so both are built in one pass: [Migrate skips a precomposed non-ASCII label it counted exactly](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b).

## Files

- `skills/migrate/scripts/migrate-asks.py`: new `extends()`; `joins_first()` and `label_len()` use it.
- `skills/migrate/references/rules.md`: the bullet about a label whose second code point joins the first lists the new characters.
- `README.md`: the § Sizes rows for `migrate`'s `rules.md` and the `migrate` total, re-measured with `wc -w` (`tests/check-sizes.sh` fails otherwise).
- `tests/fixtures/migrate/label_tag/`, `label_halfwidth/`, `label_sara_am/`: `before.md` and `after.md` each; the other options convert, the extended line stays in the body.
- `tests/fixtures/migrate/label_zwj/skip`: the first line of that file changes from `may have counted differently` to `ask-label-invalid`, if `label_len()` now discounts its ZWJs (measured on a prototype: the comment is still skipped and untouched, with the key's reason).

## Verification

Section `migrate` in `tests/smoke.sh` (`tests/smoke.sh --only migrate`); no change to the script itself, the fixture loops pick up the new folders and compute the skip counts. Fail-before and pass-after:

- Fail before: `label_tag`, `label_halfwidth` and `label_sara_am` stop at "migrate case ...: not its after.md", because main converts three options. Measured by running the 50 existing fixtures and the three new ones through `migrate-asks.py` on a scratch board built outside the repo: main differs on all three, 50 existing cases pass.
- Pass after: the same run with the prototype gives every one of the 53 matching, except that `label_zwj` skips with `ask-label-invalid`, hence the `skip` file edit.
- Do the smoke fix [A failing migrate fixture prints a cat usage error](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027) first, so the fail-before run prints a diff.
- `bash -n` and `python3 -m py_compile` on the script; `tests/check-sizes.sh`.

## Done when

- A label whose second code point is a tag character, U+FF9E, U+FF9F, U+0E33 or U+0EB3 is read as no option, and the comment converts with the options that remain.
- The three new fixtures are red on main and green after; every other fixture keeps its result.
- `tests/check-sizes.sh` passes with the new word counts.

## Risks

- The list comes from the Unicode grapheme-break classes Extend and SpacingMark as Swift applies them; a code point added to those classes later is not covered until the list grows. Python's tables and Swift's already differ in places the rules page accepts.
- `label_zwj` changes its skip reason, which is visible to anyone reading the fixture. The comment is untouched either way.

## Recommendation

Build, with [Migrate skips a precomposed non-ASCII label it counted exactly](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b) folded into the same change, because both edit the same three functions and share one helper.

## Source

A note from the review of [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c).
