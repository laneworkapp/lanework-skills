---
schema: 1
kind: card
title: "migrate-asks reads the waiting key only as waiting or waiting :"
order: 5120
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T09:24:07Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:24:07Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`migrate-asks.py` reads a card's `waiting.comment` only when the key is spelled `waiting` or `waiting :`, and misses `"waiting":`.

## What is wrong

`waiting_comment` in `skills/migrate/scripts/migrate-asks.py` matches the key with `waiting\s*:`. The validator passes `"waiting":` and `'waiting':`, which the app reads as `waiting`. On a card written that way the function returns no comment id, so the migration treats the card as waiting on nothing and may convert the ask it is waiting on as if it were not the open one.

The shell readers take the key from the shared key rule in `lib.sh` (`FM_KEY_FN`); this reader is Python, with its own pattern. [The Python restamps card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) was shaped without it and is approved, so it is not reopened here.

## Source

Split from [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24), on counsel's call. Not shaped: needs its repro on a throwaway board and the exact effect on `convert`.
