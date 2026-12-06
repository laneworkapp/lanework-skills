---
schema: 1
kind: card
title: "post-ask lands an ask whose body file is not UTF-8 on a board older than guide v130"
order: 229376
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T04:37:05Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:56:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**`post-ask.sh` on a board older than guide v130 lands the ask comment, then dies on a bad byte in the ask's own `--body` file, and leaves `waiting` unset with no message saying so.**

## What is wrong

- On a board at guide v130 or newer, `lint-ask.sh` refuses such a body first (`not-utf8`, exit 1, nothing written). Below v130 there is no such gate.
- Under a UTF-8 locale the comment lands, then `sed` fails with `RE error: illegal byte sequence`. The exit is 1, the card's `waiting` is not set, and the set-by-hand message does not print. Under `LC_ALL=C` the same call works.
- Seen by the reviewer of [post-ask refuses a card that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc), on boards at v100 and v104. The merge-base behaves the same, so that card did not cause it.

## Scope

- Check the ask's `--body` file with `utf8_free` beside the card check, before anything is written, with the same refusal wording and exit 1.
- Only `post-ask.sh` and its docs row; no change to `lint-ask.sh`.

## Done when

- A bad byte in the body file on a pre-v130 board is refused with exit 1 and no comment, in both locales.
- Each new case is red with its fix taken out, green with it.
