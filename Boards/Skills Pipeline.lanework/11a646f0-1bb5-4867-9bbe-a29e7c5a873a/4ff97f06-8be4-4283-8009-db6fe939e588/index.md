---
schema: 1
kind: card
title: "read-board reads a duplicated title or order first-wins where the app reads last"
order: 8192
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T07:49:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T07:49:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
`read-board.sh` reads a duplicated `title` or `order` key from its first occurrence, where the app reads the last.

## What is wrong

With two `title:` lines (or two `order:` lines) in one frontmatter, `skills/lanework/scripts/read-board.sh` prints the first, through `parsed()` (line 56), which calls the parser's `Doc.get`. The app reads the last occurrence, and `heal-board.py` already has `Doc.last` for exactly that (its docstring: the one the app reads). So a card with a duplicated key is shown under one title or position by the app and another by the read.

This is older behaviour, not new: the line-read script took the first too. It matters when an agent picks a card by what the read shows.

## Proposal

Read `title`, `order` and `cite-as` through `Doc.last`, and keep `Doc.get` only where a duplicate is a damage the heal reports.

## Files

- `skills/lanework/scripts/read-board.sh`: `parsed()` at line 56 and its callers.
- `tests/smoke.sh`: the read-board section, a card with two `title:` lines and one with two `order:` lines.

## Verification

Throwaway board: duplicate keys with different values print the later value.

## Done when

- The read agrees with the app on a duplicated `title`, `order` and `cite-as`.
- Boards with no duplicates read identically.

## Risks

- `skills/watch/scripts/arm-pass.sh` reads `order` its own way and would still differ; the fix here does not reach it.

## Source

A note from the review of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) and [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4).
