---
schema: 1
kind: card
title: "read-board truncates a folded title and prints a wrong id for a title with a tab"
order: 8192
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:42:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:12:01Z
---
## What is wrong

`title_of` reads one line, so a title the app's YAML writer folded over two lines shows only its first line. And the `IFS=$'\t' read` pipeline splits a title that contains a tab, so the short id printed is wrong.

## Repro

A card whose frontmatter is `title: long text,` followed by an indented continuation line prints only the first line (3 of 1229 cards on one real board). A card titled `tab<TAB>inside` prints `tab  [inside\t8]` in place of its id.

## Files

- `skills/lanework/scripts/read-board.sh:21` and its read loop
- `skills/lanework/scripts/lib.sh` (`fm_value`)

## Done when

A folded title prints whole on one line, and a tab in a title cannot shift the id column. Smoke covers both.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
