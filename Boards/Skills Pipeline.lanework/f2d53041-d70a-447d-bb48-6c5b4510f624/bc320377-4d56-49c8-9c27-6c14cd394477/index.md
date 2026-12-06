---
schema: 1
kind: card
title: "Small leftovers from the fix reviews"
order: 24576
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-05T17:10:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:13Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Three one-line fixes from the fix reviews: a wrong script name in a comment, two gaps in a helper doc, and a test pipe that can stop a smoke run without a message.

## What is wrong

- `skills/migrate/scripts/migrate-asks.py`, comment above `NOT_SPACING_MARKS`: "(Myanmar, Tai Tham, Cham, Ahom)". None of the code points is Cham; U+AA7B and U+AA7D are Myanmar.
- `docs/scripts/lanework.md`: the `fm_title` row does not say it reads by the line and key rule of `fm_value`, and the awk-fragment list omits `FM_KEY_AWK`.
- `tests/smoke.sh`, `sec_arm_pass`: the `RLP=` assignment pipes `arm-pass.sh` into an `awk` that ends with `exit`. Under `pipefail`, a writer still printing gets SIGPIPE and the run stops there, silently (status 141, seen with a slow stand-in writer).

## Proposal

- Drop "Cham" from the comment.
- `fm_title` row: point at the `fm_value` row for the line and key rule, without restating it.
- Awk-fragment list: name `FM_KEY_AWK`, the CR drop and key rule of `fm_value`, `fm_last` and `fm_title`. [The restamp keys fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) adds `FM_KEY_FN` to this list, so write the entry around what it left.
- `RLP=`: `awk` reads all its input and prints the first match only. No `|| true`, which would hide a real `arm-pass.sh` failure.

A search of `sec_arm_pass` found no other pipe into an early exit; the worker repeats it.

## Files

| path | change |
|---|---|
| `skills/migrate/scripts/migrate-asks.py` | comment only |
| `docs/scripts/lanework.md` | `fm_title` row, awk-fragment list |
| `tests/smoke.sh` | the `RLP=` pipe in `sec_arm_pass` |

## Verification

- Before: the three texts above are in `main`. After: they read as proposed, the docs checked against `lib.sh` as merged.
- The sections `tests/scope.sh main` names pass. No new smoke case: no script changes what it does.

## Done when

- "Cham" is gone from the comment.
- The docs name `FM_KEY_AWK` and the `fm_title` row points at the `fm_value` rule.
- No pipe in `sec_arm_pass` ends its reader early, and the named sections pass.

## Risks

- Lands after the restamp keys fix, which is unmerged and has not yet changed `lib.sh` or this docs page.
- Shares one branch and one run with [the heal order sub-case](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88614853-98c5-4609-9908-8534646bc8d5).
- [The dead virama test](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4) edits another part of `migrate-asks.py`: either order.

## Open calls

None.

## Recommendation

Build, after the restamp keys fix merges: three small corrections, one worker (sonnet).

## Source

Notes from the reviews of [Migrate joins 31 spacing marks](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0), [the shell readers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2), [the live-lock case](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48) and [the retired-key merge](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7).
