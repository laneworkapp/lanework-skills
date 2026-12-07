---
schema: 1
kind: card
title: "label-card writes to the labels key the app does not read when a card has two"
order: 235520
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:38:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:37:03Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
On a card with two top-level `labels:` keys, `label-card.sh` reads and writes the last one, which is the one the app reads.

## What is wrong

`union_labels` (`skills/lanework/scripts/lib.sh`) takes the first `labels` key, for its read and its write. Run on throwaway boards:

- Exit 0, and the new label lands in the first key, where the app does not show it.
- A label held only by the first key is judged as held: there, in a spelling the app does not read, it refused the call.

The board validator passes such a card. The app reads the last occurrence and keeps earlier ones (`FrontmatterDuplicateKeyTests` in the app's tests, read).

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c1f9bd3-4523-490c-9d3e-a28fff42c965/72285292-99e3-4e2d-a1fe-f65052d761ae).

- With `labels` written twice or more, `union_labels` takes the last occurrence for everything: the entries held, the `single` and hidden-spelling checks, the comments and the rewrite.
- Earlier occurrences are never parsed and never changed.
- The last span is picked in `union_labels` itself, from `Doc.spans`. `Doc.raw_lines` and `Doc.set` both aim at the first, so neither serves here. The key line's comment is carried as `Doc.set` carries it.
- Not: a refusal, removing earlier keys, merging the lists, any edit to `heal-board.py`.

## Files

- `skills/lanework/scripts/lib.sh`: `union_labels` and its comment block.
- `skills/work/scripts/label-card.sh`: header, which key a doubled `labels` writes.
- `docs/scripts/work.md`, `docs/scripts/lanework.md`: the same, at `label-card.sh` and `union_labels`.
- `tests/smoke.sh`: the cases below.

## Verification

Throwaway boards, with and without a validator, two and three `labels` keys.

| Case | Before | After |
|---|---|---|
| Add a new label | Lands in the first key | Lands in the last; every earlier key and other line byte-identical |
| Label held only by an earlier key | No-op or refusal | Added to the last |
| Label held by the last key | Read from the first | No-op, file untouched |
| `single` value in an earlier key only / in the last | Blocks / may not block | Adds / blocks |
| Earlier key is valid YAML but not a list | `labels is not a list` | Writes the last |
| Comment in the last list; empty last key | Not read | Comment kept; the key takes the label |

- An earlier key that is broken YAML does not stop the write on a board with no validator. With a validator the card already fails as read, and that refusal stays.
- Exit 0 and validator clean on each write. One-key cards and `file-card.sh` cases unchanged.
- `lib.sh` is a full-run row: the whole suite. `bash -n`.

## Done when

- A label added to a doubled card shows in the key the app reads, with no earlier byte changed, and every case passes.

## Risks

- The earlier keys stay until the app next writes the card, which removes them. Ruled: a script does not drop a person's text.
- **Order**: after [the traceback fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) (in flight), [the dropped-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) and [the misread card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4) are on `main`, or last on their landing branch: same lines. After [restamp keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`label-card.sh`). [Heal v11](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) changes the loaded module: rerun the cases after whichever lands second. Never beside [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc). [Comments over several lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) and [the file-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8) also touch `union_labels`.
- One worker, sonnet, adversarial review: a rewrite of card data on a shape no validator flags.
- **Back to counsel if**: the app reads another occurrence for `labels`; the last span cannot be written without editing `heal-board.py`; the misread card lands a test that refuses a second top-level key.

## Open calls

None.

## Recommendation

Build, after the three cards on the same lines: a small change that ends a silent no-show.

## Source

[The shaping record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4/c6c9a602-d559-4755-9a90-70a5abd72e3b) and [counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4/b7ba051b-998e-4f0a-a8dd-5631d590e567) on [the misread labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4).
