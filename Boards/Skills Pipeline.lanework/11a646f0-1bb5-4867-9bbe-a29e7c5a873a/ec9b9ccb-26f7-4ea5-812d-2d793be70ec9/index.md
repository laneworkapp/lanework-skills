---
schema: 1
kind: card
title: "lint-leases and arm-pass read session and name differently in a few hand-written shapes"
order: 8192
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:52:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T23:52:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`lint-leases.sh` and `arm-pass.sh` read a comment's `session` and `name` differently in a few hand-written shapes, now that `arm-pass.sh` reads a quoted value first.

## What is wrong

- `skills/work/scripts/lint-leases.sh` has not been given the quoted-first read `skills/watch/scripts/arm-pass.sh` `row()` now has: flow `"merge" }`, a bare `merge"`, and block `"merge"` followed by blanks or a `#` comment read differently between the two.
- In `row()` the next-key cut needs no blank after the colon: `merge x:y` reads `merge`, and `fix: a` reads empty.
- Older: a bare `merge|x`; a block `name: board` as the last key prints `agent`; a quoted block session over several lines.

## Proposal

- One shared reader in `skills/lanework/scripts/lib.sh` for `session` and `name`, used by both scripts; cases in `tests/smoke.sh` `sec_arm_pass` and `sec_lint_leases` that run the same shapes through both.

## Verification

- The disagreeing shapes red before, green after; `tests/smoke.sh --only arm_pass,lint_leases`.

## Source

Notes from the review of [The merge-comment smoke cases pass on a prefix match and skip the real-then-merge order](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471) and [arm-pass reads the wrong session from a block-form by map, so it disagrees with lint-leases on a merge comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed717d37-4525-436b-ab5a-f8c6b7ab6f61).
