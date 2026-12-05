---
schema: 1
kind: card
title: "post-ask on a CRLF card posts the question and then fails to mark the card"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T13:53:00Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T13:53:00Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`post-ask.sh` on a card whose `index.md` has CRLF line ends posts the question, then fails to restamp the card.

## What is wrong

Seen on a throwaway board while shaping the shell-reader fix: the ask comment lands, and the card gets no `waiting` mark and no new `modified`. The owner is not told a question is waiting.

## Proposal

Refuse before the ask is written, using the one CR guard in `lib.sh` that the shell-reader fix adds.

## Verification

A CRLF card: `post-ask.sh` exits non-zero and no comment folder appears. `tests/smoke.sh --only post_comment,lint_ask`.

## Source

Found while shaping [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2); its counsel ruled it out of that card.
