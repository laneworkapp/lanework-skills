---
schema: 1
kind: card
title: "smoke: the heal's byte-order-mark check calls a helper the runner never loads, so it never runs"
order: 11264
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T14:02:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:02:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
`tests/smoke.sh` (near line 6239, the heal's byte-order-mark case) calls `has_bom`, which is defined only in `skills/lanework/scripts/lib.sh` and never sourced by the runner. The call prints "command not found" and the check passes without running.

## Wanted

- The case sources or defines the helper, and fails when the heal leaves the mark in place.
- A sweep of `tests/smoke.sh` for any other helper it calls and never defines.

## Seen

Found by the builder of the `lanework` references cut, 2026-12-06. Not reproduced by me.
