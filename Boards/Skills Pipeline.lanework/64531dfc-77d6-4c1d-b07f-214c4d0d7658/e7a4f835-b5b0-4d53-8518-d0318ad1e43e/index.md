---
schema: 1
kind: card
title: "arm-pass warns `unstaked` for a card that carries a merge comment"
order: 12288
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}, {text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:42:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:12:06Z
---
## What is wrong

`arm-pass.sh` takes an agent-signed comment on an Active card with no lease as a sign that a session is working it without a lease. The merge skill's comment is signed `{name: claude, kind: agent, session: "merge"}`, and only the names `board`, `healer` and `shortcuts` are excluded, so any merged card sitting in Active gets the warning.

## Repro

A card with a merge comment, moved to Active with no lease: the arm pass prints `unstaked ... comments/<uuid>/index.md`.

## Files

- `skills/watch/scripts/arm-pass.sh:76-79`, `:134`, `:165`
- `skills/merge/references/rules.md` (the merge comment's stamp)

## Done when

A merge comment does not count as work on the card. Smoke covers an Active card whose only agent comment is the merge comment.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
