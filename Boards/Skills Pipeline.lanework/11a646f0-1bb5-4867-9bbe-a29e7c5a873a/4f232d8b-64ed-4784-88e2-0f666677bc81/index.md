---
schema: 1
kind: card
title: "Heal also drops comments inside config and icon values it rewrites"
order: 1024
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T16:09:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T16:09:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Heal repairs outside card labels also drop comments written inside the value they rewrite.

## What is wrong

Measured on throwaway boards while shaping the labels case: a comment is lost from `config` under rule H05, from trailing comments under H18 and H19, and from `icon` under H03.

## Proposal

Decide for these what the labels card decides: record the comment before the rewrite, or leave the key as written. The app's healer changes first and the port follows.

## Source

Counsel's check of [A heal that rewrites labels drops the comments inside the list](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7).
