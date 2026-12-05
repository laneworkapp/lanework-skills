---
schema: 1
kind: card
title: "A heal of an old-form label drops the comments inside the labels list"
order: 2048
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T13:53:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T13:53:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A heal repair of an old-form label (rule H09) silently drops the comments inside a `labels` list.

## What is wrong

Both healers rewrite the list and lose any `#` comment in it. Reported from a throwaway-board run while shaping the label-write fix; not reproduced separately here. That fix points users at the heal when it refuses an unreadable entry, so the loss becomes easier to reach.

## Proposal

`heal-board.py` is a hand port of the board's healer, so agree the behaviour with the app first, then keep the comments or say that they are removed.

## Verification

A card with a commented old-form `labels` list: the dry run names the comment, and after apply it is kept or recorded on the card.

## Source

Found while shaping [label-card drops a comment inside a block labels list, and a case-only match adds nothing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f).
