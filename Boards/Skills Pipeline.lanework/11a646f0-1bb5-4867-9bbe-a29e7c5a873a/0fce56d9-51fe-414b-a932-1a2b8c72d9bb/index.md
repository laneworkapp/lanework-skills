---
schema: 1
kind: card
title: "Answer kind read as not the owner's in block-form comment and digit-key shapes, and with Unicode spaces"
order: 6144
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}, {text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T06:58:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T06:58:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Two scripts read a comment author's `kind` differently from the app in a few hand-written shapes, so an answer by a person is treated as not theirs.

## What is wrong

`skills/watch/scripts/arm-pass.sh:74` and `skills/work/scripts/lint-waiting-clears.sh:63` both read `created.by.kind` with the same cut. They agree with each other, but not with the app, which trims the value and compares it, lowercased, to `human`. Shapes that differ:

- A block-form `by` with a bare value and a trailing comment, `kind: human # me`. The scripts keep `human # me`, because a YAML comment is not stripped, and read it as not the owner. The app reads human. Flow form with a trailing comment is fine.
- A bare value followed in block form by a key whose name has a digit (for example `v2:`). The cut at the next key only matches letters, underscore and hyphen, so the value runs on into the next key. The app reads human.
- The app's whitespace trim also removes a no-break space and the other Unicode space separators. The scripts trim spaces and tabs only, so `kind: "human"` with a no-break space reads as not the owner in both.

Effect: an answer that clears a waiting mark is not recognised as the person's, and `arm-pass.sh` and the lint treat the card as still unanswered. These are rare hand-written shapes.

## Proposal

- Cut a bare value at a ` #` comment before the key cut, and let the next-key cut match any key name (letters, digits, underscore, hyphen).
- Trim the same set the app trims: spaces, tabs, and the Unicode space separators, around the value.
- Keep the two scripts on the same code so they cannot drift apart again.

## Files

- `skills/watch/scripts/arm-pass.sh`: the `kind` read in `row()` (line 74).
- `skills/work/scripts/lint-waiting-clears.sh`: the same read (line 63).
- `tests/smoke.sh`: cases in the arm-pass and lint-waiting sections for the block-form comment, the digit key, and a no-break space.

## Verification

Smoke cases on a throwaway board with an ask, `waiting` removed and an answer `in-reply-to` it, once per shape. Both scripts must read each as the person's, and must keep reading `humanoid`, `human-bot` and `robot` as not.

## Done when

- Both scripts read the three shapes as the app does.
- The existing kind cases still pass unchanged.

## Risks

- BSD awk and bash 3.2 only: no Unicode-aware class there, so the no-break space needs its bytes spelled out.
- This merges two follow-up notes from one build: the block-form shapes and the Unicode-space trim.

## Source

A note from the review of [An answer stamped with a capitalised kind is not seen as the owner's](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8fd5acae-c950-480c-b8e4-ed48abf2ac64).
