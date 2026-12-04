---
schema: 1
kind: card
title: "Dead none guards remain in two smoke loops"
order: 4096
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:02:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:02:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Remove the `none` guards left in two smoke loops that no longer have a `none` value.

## What is wrong

The version loops in `tests/smoke.sh` at line 1994 (`for g in 120 128; do`) and line 2047 (`for g in 120; do`) had `none` in their lists, dropped in the ask-gates work because a board with no guide now reads as current. Each loop body still carries `[ "$g" = none ] ||` before `mkguide`, so the guard is dead code. It suggests a case that no longer runs.

## Proposal

Delete the dead `[ "$g" = none ] ||` guard in those two loop bodies. Other loops that still list `none` keep theirs.

## Files

- `tests/smoke.sh`: lines 1994 and 2047.

## Verification

`tests/smoke.sh` passes with the same count of checks as before the edit.

## Done when

- The two guards are gone and the smoke pass count is unchanged.

## Source

A note from the review of [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63).
