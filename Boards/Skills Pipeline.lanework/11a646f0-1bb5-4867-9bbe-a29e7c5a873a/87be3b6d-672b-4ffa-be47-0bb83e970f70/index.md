---
schema: 1
kind: card
title: "label-card prints a traceback for an unquoted hash inside a flow label entry"
order: 4096
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T17:10:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T17:10:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A card with an unquoted ` #` inside a flow label entry makes `label-card.sh` print a Python traceback.

## What is wrong

`{text: a #b, …}` is cut as a comment, and the script exits 1 with a raw `ParseError`. Nothing is written, and the board validator rejects the same card. Only the message is wrong.

## Proposal

Catch the parse error and name the card in one line.

## Source

A note from the review of [label-card drops a comment inside a block labels list, and a case-only match adds nothing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f).
