---
schema: 1
kind: card
title: "The merge reader takes a comment inside a multi-line brace value as part of a key name"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T22:24:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:47:00Z}
---
The merge skill's own frontmatter reader takes a comment inside a multi-line brace value as part of a key name.

## What is wrong

`skills/merge/scripts/lanework-merge.py` has its own reader. Probed directly on a value holding a `#` comment over two lines, it returns a key named like `# why tint`. No merge was run, so what a merge then writes is not measured.

It is not a port of the app's healer, so it waits on nothing.

## Source

Found by [counsel](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc/81522df3-908d-43c5-a724-7ff788aba046) while shaping [the same misreading in the heal](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc).
