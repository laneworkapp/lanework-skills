---
schema: 1
kind: card
title: "The heal order sub-case stops before its message when a lane line is missing"
order: 4096
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T17:17:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T17:17:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
In `tests/smoke.sh`, the order sub-case of `sec_lane_actors` assigns `LD=$(grep -n '^lane Done:' …)` and its sibling under `set -euo pipefail`. When a lane line is missing, `grep` exits 1 and the script stops before the assertion's message prints, so the failure names nothing.

## Proposal

Add `|| true` to those assignments so the assertion runs and prints its message.

## Source

A note from the review of [The heal smoke order sub-case passes before the fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe5288de-e98a-48d5-a7ff-a7def60484cf).
