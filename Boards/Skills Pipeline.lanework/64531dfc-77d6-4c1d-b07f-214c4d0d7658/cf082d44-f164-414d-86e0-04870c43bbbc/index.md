---
schema: 1
kind: card
title: "A lane whose title is written with escapes or single quotes cannot be named"
order: 6144
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:42:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:12:02Z
---
## What is wrong

`strip_quotes` trims only the outer quotes, so `lane_by_title` compares the raw YAML text. A lane titled `Odd "lane" \ x` is reachable only as its escaped form, and a lane written as `'It''s single'` or a double-quoted `"Café"` is not reachable by its real title at all. `read-board.sh` prints the same raw form: `Quote \"double\"` for a card, and a trailing real quote is stripped from an unquoted title.

## Repro

`file-card.sh <board> "It's single" ...` gives `no lane "It's single"` on a board that has that lane. Same for `"Café"` and for `move-card.sh` with the escaped-quote lane.

## Files

- `skills/lanework/scripts/lib.sh:60` (`strip_quotes`), `:62-70` (`lane_by_title`)
- `skills/lanework/scripts/read-board.sh:21` (`title_of`)

## Done when

A title is decoded as YAML reads it (double-quoted escapes, doubled single quotes) before it is compared or printed. Smoke covers a lane and a card with each quoting.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
