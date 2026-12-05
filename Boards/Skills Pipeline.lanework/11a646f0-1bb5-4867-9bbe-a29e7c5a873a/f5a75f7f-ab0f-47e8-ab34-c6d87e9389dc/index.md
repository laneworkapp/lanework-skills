---
schema: 1
kind: card
title: "A comment inside a multi-line brace value is read as part of a key name"
order: 1024
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}, {text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T16:38:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T16:38:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A comment inside a `{…}` value written over several lines is read as part of a key name, so a wrong key is written into the file.

## What is wrong

`icon: {glyph: star, # why` with `tint: x}` on the next line reads as a mapping with the key `# why tint`. Both healers do this, under rules H17 and H03. The reader is shared through `lib.sh`, so a script's own write can reach it with no heal run. The same comment inside a `[…]` list fails to parse and the file is left as written. Confirmed on throwaway boards.

## Proposal

Read the comment out of a multi-line `{…}` value, or refuse the value as the list case does. The app's healer is checked for the same behaviour. This lands before or with the labels port.

## Verification

The shape above reads with only `glyph` and `tint`, or is left byte for byte as written.

## Source

Found while shaping [A heal drops comments inside values it rewrites outside labels](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81); ruled its own card by counsel there.
