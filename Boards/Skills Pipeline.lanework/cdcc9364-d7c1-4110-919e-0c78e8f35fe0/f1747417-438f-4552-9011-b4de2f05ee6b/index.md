---
schema: 1
kind: card
title: "Check for fswatch before the arming pass, not after it"
order: 16384
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T17:10:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T17:10:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A watch learns that `fswatch` is missing only after the arming pass may already have answered comments and started work.

## What this is

The watch skill checks for it only when it starts the watcher. A check before the arming pass would stop first.

## Source

A note from the review of [arming.md promises a polling fallback without fswatch; watch-boards.sh exits 2 instead](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd152732-dee5-4745-923d-94e95131531f).
