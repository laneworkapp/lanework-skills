---
schema: 1
kind: card
title: "heal-descriptors reads title and order only in the plain spelling"
order: 15360
labels:
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T01:24:06Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:11:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
`heal-descriptors.py` reads a lane's `title` and `order` by the same key rule as the board readers, so a lane with a spaced or quoted key is no longer passed over.

## What is wrong

Run on main `8197922a`, on throwaway pipeline boards.

- **`"title":`, `'title':`, `title :`**: the lane is dropped without a line. With all eight lanes so spelled the run reports `lanes: none`; with three, `no known lane set`, so no lane gets a descriptor; with one, that lane alone is missed.
- **`title` written twice** is read from its first line, where the validator and the app take the last.
- **`order :`** reads as no order, so lanes list by title.
- **`kind`** has the same plain-only reader, `Document.kind()`, which nothing calls.

## Proposal

As the [counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3/6c80354c-33b6-4282-8511-4194c3e00e45) rules it.

- `title()`, `plain_title()` and `order()` find their line with the key function [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) adds to this script. No second rule.
- A repeated key reads from its last entry. A last entry that gives no value is not replaced by an earlier one.
- Values are read as today. Only the key's name changes.
- `Document.kind()` is removed.
- A lane with no title stays silent.

## Files

| path | change |
|---|---|
| `skills/heal/scripts/heal-descriptors.py` | the three readers use the key function and the last entry; `kind()` removed |
| `docs/scripts/heal.md` | the Reads row: how a key is read, and that the last of a repeated key counts |
| `tests/smoke.sh` | cases inside `sec_heal_descriptors` |

No flag or exit code changes.

## Verification

Tests land first in their own commit. Red today:

- A pipeline board with `"title":`, `'title':` and `title :` lanes prints the same change lines as its plain twin, and `--apply` then validates. Compare the lines, not the digest, which covers the board's path.
- A lane with `title: Zed` above `title: Ideas` is read as `Ideas`.
- Two lanes outside the set, ordered by `order :` against their title order, are listed by `order`.
- `"title": <title> # note` draws the `#` comment info line.

Green before and after:

- Every existing heal-descriptors case.
- On a board with plain keys only, the same path gives the same digest and `--apply` writes the same bytes, stamps aside.

Smoke: `tests/scope.sh main` decides. By its map (read, not run) that is `static,braces,heal_descriptors,label_kinds,lane_actors,lint_ask,signature,usage_guard`.

## Done when

- A spaced or quoted `title` or `order` is read as its plain spelling is.
- The cases above pass, and the red ones were seen red.
- `docs/scripts/heal.md` says how a key is read.
- The sections `tests/scope.sh main` names pass.

## Risks

- **Builds after [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) land**, never beside them: same file, same smoke section, and it uses their function. That card is not built yet.
- A lane newly read can now be written by `--apply`. The dry run and `--expect` gate that.
- The five fixes in build leave this script alone and share `tests/smoke.sh` only.

## Open calls

None.

## Recommendation

Build, after [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711): reproduced, and the change is three small readers and one deletion.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711/ba85f2b2-62c7-4c26-80e9-f7ab281f11af) on [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711).
