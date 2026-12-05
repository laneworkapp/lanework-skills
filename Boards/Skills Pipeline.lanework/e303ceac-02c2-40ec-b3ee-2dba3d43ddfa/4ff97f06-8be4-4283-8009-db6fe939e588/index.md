---
schema: 1
kind: card
title: "read-board reads a duplicated title or order first-wins where the app reads last"
order: 187392
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T07:49:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T00:55:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`read-board.sh` and `arm-pass.sh` read a duplicated `title`, `cite-as` or `order` key from its last occurrence, the one the healer says the app reads, and still agree with each other.

## What is wrong

With two `title:` lines (or two `order:` lines) in one frontmatter, `read-board.sh` prints the first: its `parsed` helper calls the parser's `Doc.get`, and its `raw` helper (the printed `order` and the board `id`) takes `raw_lines`, also the first. `heal-board.py` has `Doc.last`, whose docstring calls it "the one the app reads", and `heal_stacks` reads a lane's `order`, `stack` and `collapsed` through it. The duplicate board passes `lanework-validate.py`, so a valid board can carry one.

Repro on a throwaway board (one lane): a card with `title: first`, `title: second`, `order: 20`, `order: 5`, and a card with `order: 10`. `read-board.sh` prints `20 first` last, after the `10` card. By the last-wins reading it is `5 second`, first.

What could not be confirmed: this repo has no statement of which duplicate the app reads for a card's `title` or `order`. The guide (the board's `CLAUDE.md`) is silent, HEAL.md says only that a key written twice is "left alone", and `Doc.last` is used for lane keys only. Last-wins for a card is the healer's stated reading carried over, not something read in the app.

Today `read-board.sh` and `arm-pass.sh` agree on a duplicated `order`, both first-wins (`arm-pass.sh` reads it with `fm_value` in three places: the lane order, the Approved pick, the card sort). Changing only read-board would split them, so the card's old risk ("arm-pass would still differ") is a new fault the fix would create, not an existing one.

## Proposal

- `read-board.sh`: `parsed` reads through `Doc.last` (guarded by `has`, as now), and `raw` takes the last span of the key (`d.spans`, which the board's own healer has too) instead of `raw_lines`. `title`, `cite-as`, `order` and the board `id` all follow. The fallback line read (a file the parser cannot read) stays first-wins: it has no parse to say which is last, and such a file is already damaged.
- `lib.sh`: new `fm_last <file> <key>`, `fm_value`'s byte-wise read keeping the last matching line. `arm-pass.sh` reads `order` through it in its three places, so both listings still agree.
- `fm_value` stays first-wins for every other key. The approved title reader [aa1e1431](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979) (`fm_title`) takes the first `title:`; reading the last is one condition there, done by whichever card lands second.
- `heal-board.py` is not touched.

## Files

- `skills/lanework/scripts/read-board.sh`: `parsed` and `raw`; the header says a duplicated key reads from its last occurrence.
- `skills/lanework/scripts/lib.sh`: `fm_last`.
- `skills/watch/scripts/arm-pass.sh`: the three `fm_value ... order` reads become `fm_last`.
- `tests/smoke.sh`: cases in `sec_arm_pass` beside the read-board ties and titles group.

## Verification

Smoke section `arm_pass`, on a throwaway board:

- A card with two `title:` lines prints the later title; a card with two `order:` lines prints and sorts by the later value (fixture above). Before the fix the first is printed, so it fails there.
- The same board through `arm-pass.sh`: its card order matches `read-board.sh`'s.
- A board with no duplicates reads byte-identically (the existing read-board cases, including the 1200-card timing case, pass).

## Done when

- A duplicated `title`, `cite-as` and `order` reads from its last occurrence in `read-board.sh`, and `order` in `arm-pass.sh` too.
- Boards with no duplicates read identically.

## Risks

- ~~The premise (the app reads the last) is the healer's, confirmed for lane keys only. If the app reads the first for a card, this change moves the read the wrong way; the owner can confirm it against the app before the card is built.~~ **ruled 2026-12-04: the skills follow the app. The app reads the last: its frontmatter reader (`FrontmatterDocument.parse`, `lastWinsValues`) takes the last occurrence of a duplicated top-level key in every document, cards included. Build as proposed.**
- `lease.sh`, `card_ref` and the other `fm_value` readers stay first-wins for `title` until `fm_title` reads the last; a listing from them can show the other title of a duplicated pair.
- The `order` change in `arm-pass.sh` touches lines no other approved card edits (`row` awk and `title_of` are elsewhere), so the order of builds does not matter.

## Recommendation

Build: one helper and a changed read keep the listings on the reading the healer states, and the `arm-pass.sh` lines keep them agreeing.

## Source

A note from the review of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) and [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4).
