---
schema: 1
kind: card
title: "Script writes put a wrong key into a file where a value holds a comment over several lines"
order: 6144
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}, {text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T22:33:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:47:00Z}
---
Script writes can put a wrong key or list item into a file, with no heal run, where a value holds a comment over several lines.

## What is wrong

- `lease.sh stake` on a card whose `icon` holds such a comment wrote `"# why tint"` as a key, and the validator passed it.
- `file-card.sh` into a lane with a commented `card-defaults.labels` list filed a label named `# why b`.

Measured while shaping, on throwaway boards.

## Verification

- `lease.sh stake` on a card whose `icon` holds a comment over several lines: today writes `"# why tint"`; after, the value is left as written.
- `file-card.sh` into a lane with a commented `card-defaults.labels` list: today files `# why b`; after, no such label.
- The shaper lists every other script path that reads a multi-line value through this reader.

## Counsel's call

A script's compaction leaves as written any key whose value holds a comment, and the lane-default read takes the comment out. `lib.sh` only; no heal changes. It waits on nothing and lands before the heal port.

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc/5c242f74-4452-4e22-94ef-16cd0f2a1a60) of [the heal-side card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc).
