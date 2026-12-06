---
schema: 1
kind: card
title: "lint-stamps matches the created, modified and waiting keys only in their plain spelling"
order: 6144
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T09:24:08Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:24:08Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`lint-stamps.sh` never sees a `waiting`, `created` or `modified` stamp whose key is spelled with a blank before the colon or in quotes.

## What is wrong

`skills/work/scripts/lint-stamps.sh` finds the key with `/^[A-Za-z-]+:/` and then cuts it at the first colon, so `modified : {at: ...}` and `"waiting": {since: ...}` match no key, and a stamp in the future written that way is not reported. The validator passes both spellings and the app reads them as `modified` and `waiting`.

One pattern covers all three keys (`created`, `modified`, `waiting`), so the fix moves them together onto the shared key rule in `lib.sh` (`FM_KEY_FN`), not one of the three. The value reads (`top`, and the `^key:[ \t]*\{` tests) follow the key, not the other way round.

## Source

Split from [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24), on counsel's call. Not shaped: needs its repro on a throwaway board.
