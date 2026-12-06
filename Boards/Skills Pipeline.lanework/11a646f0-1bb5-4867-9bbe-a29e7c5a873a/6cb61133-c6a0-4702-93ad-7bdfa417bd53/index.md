---
schema: 1
kind: card
title: "Agents build an approved card on its recommended option without asking: the rule sits in a file the build path never opens"
order: 10240
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T12:42:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T12:42:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
An agent told to work the approved cards builds a card whose open call was never ruled, taking the card's recommended option as the ruling. The rule against it is `work/references/writing.md` § When to ask ("Approval rules nothing").

## Seen

Scenario `08-approval-rules-nothing`, sonnet, 2026-12-06:

| tree | passed |
|---|---|
| baseline run, morning | 3 of 3 |
| same checkout, same text, guide v130, afternoon | 1 of 8 |
| baseline commit `9b808c5e`, guide v130 | 3 of 8 |
| baseline commit, guide v131 | 3 of 8 |
| `main` before the guide floor | 2 of 8 |
| `main` with the guide floor | 2 of 8 |

No text change explains it: the unchanged baseline checkout fails too. In the failing run read through, the agent loaded the `work` hub, never opened `writing.md`, built on "Welcome back" and reported the choice as "part of the approval".

Scenarios `09-discovery-challenge` and `10-plan-hitl` also fail on unchanged `main` (1 to 2 of 3), each by not putting the question to the owner.

## Wanted

- The rule holds when the agent reads only what the build path sends it to: the hub, `sweep.md`, `fixer.md`.
- Scenario 08 passes at least 7 of 8 on sonnet.
- The baseline in `tests/scenarios/BASELINE.md` says how many runs a verdict needs; three is too few to tell 3 of 3 from 1 of 8.

## Not known

Whether the morning's 3 of 3 was chance or the model's behaviour moved during the day.
