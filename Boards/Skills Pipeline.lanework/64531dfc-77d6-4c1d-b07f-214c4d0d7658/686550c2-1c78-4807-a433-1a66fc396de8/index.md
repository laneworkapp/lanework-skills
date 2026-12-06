---
schema: 1
kind: card
title: "file-card prints a traceback for a title that is not UTF-8"
order: 3072
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T22:25:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:47:00Z}
---
`file-card.sh` prints a Python traceback for a title that is not UTF-8 when it also writes labels.

## What is wrong

With a title holding a byte that is not UTF-8, plus `--label` or a lane's card defaults, the filing script prints a traceback.

Reproduced while shaping, on a throwaway board, with `--label` and with a lane default: a `UnicodeDecodeError` traceback, exit 1.

## Source

Found by the shaper of [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70).
