---
schema: 1
kind: card
title: "Answer kind read as not the owner's in block-form comment and digit-key shapes, and with Unicode spaces"
order: 182272
labels:
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T06:58:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:52:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`arm-pass.sh` and `lint-waiting-clears.sh` read a comment author's `kind` through one shared function, so a hand-written `kind: human` is the person's in every shape the app reads it, in any locale.

## What is wrong

The two scripts cut `created.by.kind` out of the `created` block with the same awk text: `comment_row()` in `skills/work/scripts/lint-waiting-clears.sh` and the `flush()` function inside `row()` in `skills/watch/scripts/arm-pass.sh`. A quoted value is cut at the closing quote; a bare value is cut at the next `,` or `}` and then at the next ` key:` where the key matches letters, underscore and hyphen only; spaces and tabs are trimmed; the result is lowercased. They agree with each other. Three shapes read as "not the owner" (checked on main with throwaway boards: a card with no `waiting`, a keyed agent ask, and a later comment `in-reply-to` it whose `by` is block form; the clean control prints nothing from the lint and `owner` from `arm-pass.sh`; a failing shape prints `NO-QUOTE <card> <ask>` from the lint and `unmarked` from `arm-pass.sh`):

- Block-form `by` with a bare value and a YAML comment, `kind: human # me`: the value stays `human # me` (no comment strip), not `human`. Reads as not the owner in both scripts. Flow form with a trailing comment is unaffected.
- A bare value followed in block form by a key with a digit in its name (`v2: x`): the next-key cut never matches (it allows no digit), so the value runs on. Reads as not the owner in both. A digit key after `name:` and `kind:` in either order shows it.
- `kind: "human"` followed by a no-break space (U+00A0) inside the quotes. The scripts trim spaces and tabs only. Measured: under a UTF-8 locale (this machine's `en_US.UTF-8`) both scripts still read it as the owner, because macOS awk's string comparison collates a trailing no-break or other Unicode space as equal to `human` (`"human<nbsp>" == "human"` is true there). Under `LC_ALL=C` it reads as not the owner in both (`NO-QUOTE`, `unmarked`). So the read depends on the locale of whoever runs the script; the app's own trim is locale-independent. The earlier note's claim holds for the C locale, not for the default one here.

Effect: an answer that should clear a waiting mark is not recognised as the person's, and the card is reported as still unanswered. These are rare hand-written shapes. The app's own trim set and comment handling are the earlier note's reading and were not rechecked against the app source in this pass.

Other scripts that read a `kind` do not use this cut (`grep` for the next-key pattern finds only these two files).

## Proposal

- One shared awk function, spliced in front of each program the way `SHOW_NAME_AWK` and `BOM_AWK` already are: add `BY_KIND_AWK` to `skills/lanework/scripts/lib.sh`, defining `function by_kind(blk)`. Both scripts call it, so they cannot drift again.
- In the function: cut a bare value at the first ` #` (a space, then a hash) before the next-key cut; let the next-key cut match any key name (letters, digits, underscore, hyphen); trim the value of spaces, tabs and the Unicode White_Space set (U+0085, U+00A0, U+1680, U+2000 to U+200A, U+2028, U+2029, U+202F, U+205F, U+3000), spelled out as UTF-8 byte sequences, since bash 3.2 and BSD awk have no Unicode class; compare bytewise by running both awk programs under `LC_ALL=C`, so the result no longer depends on the caller's locale; lowercase with `tolower`.
- A value that is only trimmed-away space is empty and not `human`.

## Files

- `skills/lanework/scripts/lib.sh`: new `BY_KIND_AWK` (the function, with its rules in a comment).
- `skills/work/scripts/lint-waiting-clears.sh`: `comment_row()` calls `by_kind`; the header line that says "case and surrounding spaces and tabs ignored, as the app reads it" names the Unicode spaces and the comment cut.
- `skills/watch/scripts/arm-pass.sh`: `row()`'s `flush()` calls `by_kind`; the header says the same.
- `tests/smoke.sh`: cases next to the existing kind cases in `sec_lint_waiting` (the loop over `human-bot human2 '"human x"'`) and in `sec_arm_pass` (the matching loop).

## Verification

On a throwaway board with a keyed agent ask, no `waiting`, and an answer `in-reply-to` it, once per shape. Each case fails before the change (under `LC_ALL=C` for the no-break space; the other two under any locale) and passes after:

- `kind: human # me` in block form, `kind: human` followed by `v2: x`, `kind: human` followed by `v2: x` after `name:`, and `kind: "human<nbsp>"`: both scripts read the person (the lint prints nothing, `arm-pass.sh` prints `owner` for the answer), under the default locale and under `LC_ALL=C`.
- The existing controls keep their result: `humanoid`, `human-bot`, `human2`, `"human x"` and `robot` read as not the owner; `Human`, ` human `, tab-led and the flow-form shapes read as the person.
- `kind: human#me` (no space before the hash) is not a comment: it reads as not the owner.

## Done when

- Both scripts read the three shapes as the person, in the default locale and under `LC_ALL=C`.
- The existing kind cases pass unchanged.
- The cut lives once, in `lib.sh`, and both scripts use it.

## Risks

- BSD awk and bash 3.2 only: the Unicode spaces are spelled as bytes, and a multi-byte space must not match half a character (the trim is applied to whole sequences).
- Running the two awk programs under `LC_ALL=C` must not change how they read other fields; both already do bytewise work elsewhere (`fm_value` runs under `LC_ALL=C`).
- This merges two follow-up notes from one build: the block-form shapes and the Unicode-space trim.
- The app's exact trim set is taken from the review note; if the app's set differs, the one list in `lib.sh` is the only place to change.

## Recommendation

Build: one shared function removes two copies of the same cut and closes the three shapes; the locale finding shows the no-break space is a real fault only outside UTF-8 locales, which still justifies the byte-level trim.

## Source

A note from the review of [An answer stamped with a capitalised kind is not seen as the owner's](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8fd5acae-c950-480c-b8e4-ed48abf2ac64).
