---
schema: 1
kind: card
title: "Leftovers from the title-reading reviews: two one-line readers, an undecoded citation, a quadratic trim"
order: 25600
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-04T22:35:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Titles and citations read the same in the ticket listing, link text and the board outline, and a very long title no longer stalls a watch pass.

## What is wrong

- `frontier.sh` `title_of` reads one line: a folded ticket title `one` / `two` prints as `one`.
- `cite_of` strips quotes and decodes nothing: for `cite-as: "A\\B"`, `card_ref` writes `A\\\\B`, while `read-board.sh` prints `A\B`.
- `read-board.sh` `title_of`, on its fallback only (a title or file the parser refuses), reads one line, from the first `title:` when the file is unparsed. With no `bash` on PATH it ends in a `FileNotFoundError` traceback.
- `lib.sh` `fm_title`: the two end trims (`${t# }`, `${t% }`) are quadratic whenever there is no space to trim. 243,000 characters take 2.3 s under C and 106 s under UTF-8 ([measurements](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31d0f1fd-65a3-4751-abd1-54daa5309840/6f322b06-7a72-4033-bc6e-66cedd216e28)). `arm-pass.sh` runs it on every pass.
- `tests/smoke.sh`: the long-title case uses 9,000 characters, too short for its 10-second bound to catch the trim cost in either locale.

## Proposal

1. `frontier.sh` `title_of` reads through `fm_title`.
2. `read-board.sh` title fallback calls `lib.sh` `fm_title` on the file, so a folded title prints whole and the last `title:` wins. It runs the shell that runs the script (`$BASH`, passed in), not `bash` from PATH. A failed start or non-zero exit gives the flattened line read, never a traceback.
3. `cite_of` becomes `scalar_text` over `fm_last`. `read-board.sh`'s `cite_of` fallback calls it when the raw value is non-empty, in place of its own quote stripping. A trailing `# comment` then drops from a citation.
4. `fm_title` trim: test the end character before removing it. Grow the existing long-title case until each locale's leg alone fails on today's `lib.sh` within the 10 s alarm and passes with wide margin after. The builder measures the size.

## Not covered

- `start-card.sh` `LANE`, `SRCT` and `lane_now` keep `scalar_text` over `fm_value`. `LANE` and `SRCT` name lanes that `move-card.sh` finds with `lane_by_title`, which reads the same way. Reading them with `fm_title` could name a lane it cannot find, and a failed start's rollback would leave the card in the working lane.
- `lane_by_title`, `next_cite` and the `T<n>:` / `Q<n>:` title prefix scans are unchanged. The lane lookup limit is already recorded on [arm-pass and fm_value readers mishandle folded and tabbed titles](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979).

## Files

| path | change |
|---|---|
| `skills/plan/scripts/frontier.sh` | `title_of` |
| `skills/lanework/scripts/read-board.sh` | `title_of` and `cite_of` fallbacks; `$BASH` passed in; header: the first-wins sentence no longer covers `title` |
| `skills/lanework/scripts/lib.sh` | `cite_of`, `fm_title` trim, their comments |
| `tests/smoke.sh` | new cases; the long-title case grown |
| `docs/scripts/lanework.md` | `cite_of` row, `read-board.sh` rows, `cite_of` added to the "need `perl`" line |

`docs/scripts/plan.md` does not say how a title is read; no change expected.

## Verification

Cases first, each red on `main` before the fix:

- A folded ticket title and one with a literal tab print whole on one line in `frontier.sh`.
- A card whose folded title the parser refuses, and a non-UTF-8 card with a folded title: the `read-board.sh` title equals the `arm-pass.sh` title field.
- `read-board.sh` with no `bash` on PATH and a card on the fallback: exit 0, title decoded, stderr empty.
- `cite-as: "A\\B"`: `card_ref` gives `A\\B`; `frontier.sh` and `read-board.sh` print `A\B`.
- The grown long-title case fails per locale on today's `lib.sh`.

The existing `cite_as` and `plan` sections pass unchanged. `lib.sh` changes, so the run is `full`.

## Done when

- The cases above pass and the full run is green.
- `frontier.sh`, `card_ref` and `read-board.sh` show one citation and one whole title for the same card.
- Files and docs above are updated.

## Risks

- `lib.sh` readers are called by many scripts, in bash 3.2 and two locales: build on opus, with an adversarial review.
- `cite_of` also feeds `deps.sh` ticket numbers and `resolve-ticket.sh` messages: a `cite-as: T7 # note` starts counting as `T7`, as `next_cite` already counts it. `cite_of` now needs `perl`.
- Branch from `main` after the five fixes in flight merge: [label-card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (splits `FM_KEY_AWK`, which `fm_title` splices), [stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50), [post-ask](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) and [heal v11](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (edits `heal-board.py`, whose `Doc` `read-board.sh` reads). None changes what is built here; they share `lib.sh` and `tests/smoke.sh` text.
- [Small leftovers from the fix reviews](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477) also edits `docs/scripts/lanework.md` (the `fm_title` row).

## Open calls

None.

## Recommendation

Build the four items on one branch with one builder; leave `start-card.sh` as it is.

## Source

Notes from the reviews of [A lane whose title is written with escapes or single quotes cannot be named](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc) and [arm-pass and fm_value readers mishandle folded and tabbed titles](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979).
