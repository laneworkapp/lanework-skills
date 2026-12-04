---
schema: 1
kind: card
title: "read-board is too slow on a large board"
order: 5120
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:44Z
---
This card makes `read-board.sh` read a large board in about a second by doing the whole walk in one Python pass, and it carries the two other read-board faults with it.

## What is wrong

`read-board.sh` starts several subprocesses per card (`fm_value` three times, `cite_of`, and a `pri_suffix` awk over every priority line), so its time grows with cards times priorities. The skills tell agents to read a board in one pass with it, so a large board stalls every session that follows the rule.

Repro: a synthetic throwaway board of 1229 cards (1129 in Done, one card in seven with a priority label) took 55.9 seconds. The audit saw 5.6 seconds on 146 cards and no finish within 120 seconds on a real 1229-card board.

## Proposal

One build for all three read-board cards, since they are the same lines of the same script: this card, [4c53814c](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) (ties) and [cc107d32](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4) (folded and tabbed titles).

- `read-board.sh` keeps its usage line, argument checks, exit codes and output format. After the checks, one `python3 -B` heredoc walks the board, loading `heal-board.py` by path for its `Doc` parser, the way `priorities_of` in `skills/lanework/scripts/lib.sh` already does.
- Lanes and cards: non-dot folders that hold an `index.md`, as today.
- Sort key: missing or non-numeric `order` last, then numeric `order`, then folder name. This is the guide's rule and the app's (`Ranks.sortedForDisplay` in the app's `Storage/Ranks.swift`).
- `order` prints as written, missing prints `999999999`, as today.
- Title and `cite-as` come from the parsed value with every whitespace run (tab, a folded line break) collapsed to one space, so a folded title prints whole and a tab can never shift the id. Escapes are decoded: `\"` now prints `"`.
- Priority suffix: `priorities_of` runs once as today, its output passed to Python as a `<(...)` file (not an environment variable, which a board full of priorities could overflow) and joined by card folder name.
- A file `Doc` cannot parse falls back to the line read `fm_value` does today, so one broken card never stops the read.

Rejected: skipping Done by default (changes what the one-pass read shows, and is not needed at this speed). Rejected: batching the `fm_value` calls in one awk (still no folded titles or escapes, and a second YAML reader to keep in step with `heal-board.py`).

## Files

- `skills/lanework/scripts/read-board.sh`: body replaced by the Python pass; header says ties go by folder name and titles print on one line.
- `tests/smoke.sh`: the cases under Verification, next to the existing read-board cases in the pick-order section.

## Verification

Smoke cases, each on a throwaway board:
- Two cards with equal `order`, the later folder name filed first under an earlier-sorting title: they print in folder-name order, and `arm-pass.sh` lists them in the same order.
- Two lanes with equal `order`: folder-name order.
- A card whose title is folded over two lines prints the whole title on one line.
- A card whose title holds a tab prints its correct 8-character id.
- A card with a byte-order mark and a card with broken frontmatter both still print.
- A timing case: 1200 generated cards read in under 5 seconds.
- The existing read-board cases (lane counts, priority suffixes, `Q1:` citation, exit codes) pass unchanged.

Scratch run: the 1229-card synthetic board under `mktemp -d`, old and new output compared as sorted line sets (identical) and by time.

## Done when

- `read-board.sh` reads a 1200-card board in under 5 seconds (prototype: 0.81 seconds on the 1229-card board).
- Its output on every smoke board matches today's, except tied items now in folder-name order and decoded escapes.
- Tied cards print in the order `skills/lanework/references/reading.md` states and `arm-pass.sh` uses.
- `tests/smoke.sh` passes with the new cases.

## Risks

- `read-board.sh` now needs `python3`. `priorities_of` already needed it, so no new dependency.
- `heal-board.py` changes now reach `read-board.sh` too. Its parser is the one the priority suffix already trusts.
- Out of scope, found while shaping: `arm-pass.sh` and other scripts read titles with `fm_value`, so a folded title is cut short there, and a tab in a title shifts `arm-pass.sh`'s seven tab-separated fields. Worth its own Issues card.

## Recommendation

Build, as one build that also closes the two merged read-board cards: a prototype already reads the 1229-card board in 0.81 seconds with identical lines.
