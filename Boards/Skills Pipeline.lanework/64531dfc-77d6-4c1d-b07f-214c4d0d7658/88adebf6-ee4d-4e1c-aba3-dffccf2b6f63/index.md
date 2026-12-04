---
schema: 1
kind: card
title: "A question on a board the app has not opened gets no buttons"
order: 1024
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T00:09:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:52Z
---
## What is wrong

`found-board.sh` writes no guide; the app installs it on first open. With no guide stamp `key_only_asks` is false, so `post-ask.sh` writes the old body form (`@anyone` on line 1, `- Label: text` lines) and no `ask` key. The current app reads only the key, so the comment is an ordinary comment: no question line, no buttons, not in the question list. Only the card's `waiting` mark shows. `file-question.sh` uses the same test (read, not run).

## Repro

Found a board with `found-board.sh`, file a card, then `post-ask.sh <board> <card> --body q.md --model m --for anyone --option "A: Keep" --option "B: Move"`. Exit 0; the comment body carries `Options:` lines and the frontmatter has no `ask`.

## Files

- `skills/lanework/scripts/lib.sh:138` (`key_only_asks`: no readable stamp means false)
- `skills/work/scripts/post-ask.sh:71`
- `skills/discovery/scripts/file-question.sh:84`
- App side: `Lanework/LiveStore/AskShape.swift:96-99`

## Done when

A question asked on a freshly founded board that no app has opened carries the `ask` key, or the script refuses with a line saying why. A smoke case covers a board with no guide. The choice between writing the key and refusing is an open call for the owner.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
