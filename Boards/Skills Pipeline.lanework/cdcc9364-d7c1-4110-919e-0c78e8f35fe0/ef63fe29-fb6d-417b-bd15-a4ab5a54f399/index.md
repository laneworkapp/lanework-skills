---
schema: 1
kind: card
title: "migrate-asks refusal leftovers: stdout noise from lib.sh, a one-function check, an ok line"
order: 8192
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:52:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T23:52:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Three leftovers in `migrate-asks.py`'s refusals after they were told apart.

## What is wrong

- `skills/migrate/scripts/migrate-asks.py`: a hand-broken `lib.sh` that prints to stdout is read as a guide with no number, not as a broken install.
- The `type` check covers only `key_only_asks`, not the other functions the script calls.
- `tests/smoke.sh` `sec_migrate`: the last case's `ok` line words only the first round's shapes.

## Proposal

- Separate the helper's stdout from the value read, check every function used, and reword the `ok` line.

## Verification

- A case with a noisy `lib.sh` red before, green after; `tests/smoke.sh --only migrate`.

## Source

Notes from the review of [migrate-asks refuses with a guide line of ? and the wrong remedy when lib.sh cannot be read](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12).
