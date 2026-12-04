---
schema: 1
kind: card
title: "heal skips a lane whose title line has a trailing comment, without saying so"
order: 16384
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:49Z
---
## What is wrong

`Doc.title()` returns the raw text after `title:`, so `title: "Proposed"   # gate` reads as `"Proposed"   # gate`, matches no row of the lane set, and the lane gets no change line and no skip line. The report then looks complete when a lane was left out.

## Repro

Pipeline board with the Proposed lane's title line carrying a trailing `# gate` comment and an empty body: the dry run lists the other four lanes and nothing for Proposed.

## Files

- `skills/heal/scripts/heal-descriptors.py:307-316` (`Doc.title`)

## Done when

A trailing YAML comment is not part of the title, and a lane that matches no row of a matched set gets a skip line with the reason. Smoke covers the title-with-comment case.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
