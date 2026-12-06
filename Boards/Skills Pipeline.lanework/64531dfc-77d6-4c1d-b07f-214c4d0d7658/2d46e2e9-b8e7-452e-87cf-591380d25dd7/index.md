---
schema: 1
kind: card
title: "A script write drops frontmatter lines it cannot read"
order: 34816
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}, {text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:43:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:49:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:19:50Z
---
A script write drops frontmatter lines it cannot read, and exits 0.

## What is wrong

`compact_fm` in `lib.sh`: a short-indented item, a stray line, a short key, and lines under `icon`, `waiting` or an unknown key are all lost. The validator fails the card before and passes it after. `lease.sh` reaches this at every stake, release and renewal, on boards with a validator too (read, not run).

## Order

[The multi-line comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) changes the same function: it lands first, never beside this one.

## Source

[The shaping record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/13f6b7a5-05c2-4eba-82cc-28e924e0317a) and [counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/7d6a7257-7b29-4113-b962-45ef168264b2) on [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534).
