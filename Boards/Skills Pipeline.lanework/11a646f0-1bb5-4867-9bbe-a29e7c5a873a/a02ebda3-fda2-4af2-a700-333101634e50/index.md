---
schema: 1
kind: card
title: "Four scripts still write note lines that a broken error stream can disturb"
order: 3072
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T17:10:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T17:10:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Four other scripts still write their `note:` lines bare, so a broken or closed error stream can change their exit or output.

## What is wrong

`post-comment.sh`, `file-card.sh`, `commit-board.sh` and `resolve-ticket.sh` write notes without the `side_note` helper. The helper's comment also says a signal trap is needed for the broken-pipe case, which a measurement did not bear out.

## Proposal

Route those notes through `side_note` and correct the comment.

## Source

Notes from the build and review of [The stderr notes in move-card and label-card land on stdout when stderr is a broken pipe](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8).
