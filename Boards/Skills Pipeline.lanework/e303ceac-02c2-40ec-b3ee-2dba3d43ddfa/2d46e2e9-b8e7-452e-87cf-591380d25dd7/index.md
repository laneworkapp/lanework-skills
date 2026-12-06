---
schema: 1
kind: card
title: "A script write drops frontmatter lines it cannot read"
order: 228352
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:43:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T13:02:54Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A script write leaves a frontmatter key it did not read in full exactly as written, and the write still lands.

## What is wrong

`compact_fm` in `lib.sh` rewrites a key from whatever the reader got out of it. Called directly on throwaway files, exit 0 each time:

| Key's lines | Written back |
|---|---|
| A short-indented `labels` item, a stray line, a short key inside an item | The lines are gone |
| A column-0 `- ` item after indented ones | Gone |
| A short line under `icon` or an unknown key | Gone |
| A key twice in one mapping, block or flow | The first value is gone |
| A key line indented long | Joined into the value: `"a rank: 3"` |
| An item starting `%` | Quoted |

- The validator fails each file before and passes it after, so nothing shows the loss.
- `found-board.sh` with an `--index` template holding a short line under an unknown key drops it, exit 0 (run).
- `lease.sh` runs `compact_fm` at every stake, renew and release (read, not run).

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/eec2f10c-2e47-4123-a394-d70a5b061ccc).

A guard in `compact_fm`, ahead of `heal_layout`: a key is hidden from it by the means [the multi-line comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) adds, every span of a key written twice included. Its lines then go out byte for byte.

A key is hidden when:

- a read stops before its last line, the key's own or a `- ` entry's;
- its lines yield a second key;
- one mapping inside it holds a key twice, block or flow;
- an unquoted value inside a collection holds `: `, ends in `:`, or starts with `%`, `@` or a backtick;
- a flow list holds an item written `a: b`.

Settled here:

- **All the shapes in [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534), not only the two counsel names.** One list for this guard and the later heal port.
- Block scalars, anchors, aliases and tags need nothing: `heal_layout` already leaves them.
- A read that raises is left to `heal_layout`, which skips it. A top-level one-line value is not tested.
- The tests watch the functions of the copy of `heal-board.py` that `compact_fm` loads, as `union_lane_defaults` already patches `scalar`. `heal-board.py` is not edited.
- No refusal, no stderr line, no change to `union_labels` or the lane defaults.

## Files

- `skills/lanework/scripts/lib.sh`: `compact_fm` and its comment block.
- `docs/scripts/lanework.md`: the `compact_fm` row.
- `tests/smoke.sh`: the cases below.

## Verification

Red first.

- Real `lease.sh stake`, `renew` and `release` on a throwaway board, one card per shape: the table above, a short line under `waiting` and under a block `created` stamp, `- @x`, and a two-line `tags: [a: b,` then `c]`. The key's lines byte for byte, the lease landed, exit 0, the validator's verdict unchanged.
- One filing case: `found-board.sh --index` with a template holding a faulty key. A lane's own faulty key never reaches compaction.
- Pins, green before and after: block lists at 2 and 4 spaces and at column 0; a flow value over several lines; a blank line inside a value (compacted); a comment line inside a value (left, as today); quoted text holding `: `; `a:b`; a plain value wrapped over two lines; `project: Fix: it`.
- No key under `Boards/`, `tests/` and `skills/` that compacts today is hidden. A prototype of the first two tests flagged 0 of 2973 `index.md` files read (2 not readable).
- `bash -n`, `heal-board.py` unchanged against main, and the sections `tests/scope.sh main` names.

## Done when

- Every case passes, no script's own key (`claimed`, a stamp it writes) is ever hidden, and the docs row says what is left.

## Risks

- The faulty file stays failing the validator until fixed by hand. That is the signal.
- The tests sit over a hand-written reader: a shape they do not name may remain.
- `union_labels` still rewrites `labels` from a short read: [the label-card drop](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) and [the labels-write card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4).
- Order: after [the multi-line comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1), never beside it. That one waits on [the label-card read errors card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) (`fix-label-read`). Branch from main after [the restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`fix-restamp`: `lib.sh`, `lease.sh`) and [the heal v11 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (`fix-heal-bom`: `Doc`). `fix-side-note` and `fix-utf8` are not needed.
- Never parallel with the label-card drop or [file-card and UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8): same functions.
- Back to counsel if the heal port lands first (call its test, no second copy), the comment card hides keys another way, or the guard hides a shape the app writes.

## Open calls

None.

## Recommendation

Build: a routine lease write deletes text and leaves a file that validates (sonnet, adversarial review).

## Source

[The shaping record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/13f6b7a5-05c2-4eba-82cc-28e924e0317a) and [counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/7d6a7257-7b29-4113-b962-45ef168264b2) on [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534).
