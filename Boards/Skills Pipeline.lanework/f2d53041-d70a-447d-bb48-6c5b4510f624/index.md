---
schema: 1
kind: lane
title: Approved
order: 4096
icon: {glyph: "checkmark.seal", color: "fern"}
created:  {at: 2026-09-27T20:39:07Z, by: {name: claude, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-06T01:39:52Z}
stack: {break: true, weight: 9}
presentation: list
width: 3
group: {by: "label", kind: "priority", direction: "descending"}
---
The ready-to-build queue, ranked in build order, top is next. Approving a card is the go-ahead: an agent takes the top card into Active without waiting to be asked. The spec is frozen, so a scope change bounces the card back to Shaping.
