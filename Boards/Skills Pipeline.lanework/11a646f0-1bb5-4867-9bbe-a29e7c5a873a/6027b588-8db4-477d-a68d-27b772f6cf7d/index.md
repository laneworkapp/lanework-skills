---
schema: 1
kind: card
title: "The merge-case validator probe prints one message for every way it fails"
order: 11264
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:55:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T00:55:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The validator probe in `tests/merge-case.sh` prints one fixed message for every way it can fail.

## What is wrong

- The probe checks that the board's validator copy rejects a numeric ask `for`. When the validator crashes, or exits 0, the message still says the copy has no ask rules, which sends the reader to the wrong fix.

## Proposal

- `tests/merge-case.sh`: the failure line names the exit code and whether the rule line appeared.

## Verification

- Run the probe against a crashing stub and an exit-0 stub: each prints its own line; `tests/smoke.sh --only merge`.

## Source

A note from the review of [The committed board validator has no ask rules, so the merge test cannot fail on ask shape](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/85fb8c1c-9897-4843-84fa-bf0c9c2e13a1).
