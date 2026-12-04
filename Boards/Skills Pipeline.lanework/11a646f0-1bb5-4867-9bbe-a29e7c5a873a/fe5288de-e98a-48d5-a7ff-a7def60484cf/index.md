---
schema: 1
kind: card
title: "The heal smoke order sub-case passes before the fix"
order: 2048
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T05:17:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T05:17:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The `order` sub-case in the heal smoke test passes on the code before the fix, so it does not guard the order reading it was added for.

## What is wrong

In `tests/smoke.sh` (about line 3777) the loop over `quoted`, `plain` and `order` builds a Proposed lane whose title or order line carries a trailing YAML comment, then asserts the dry run prints `lane Proposed: fill-body`. For the `order` line that assertion holds without the fix: an unreadable order only moves a lane to the end of the report, and the lane still gets `fill-body`. Measured on a scratch board with Proposed (`order: 3072 # x`) and Done both emptied: before the fix the dry run lists `lane Done` before `lane Proposed`, after it lists `lane Proposed` before `lane Done`. The sub-case does not look at that.

So the `order()` half of the lane-with-a-trailing-comment fix has no fail-before.

## Proposal

In the `order` sub-case only, also empty the Done lane's body and assert that the `lane Proposed:` line comes before the `lane Done:` line in the dry run. The `quoted` and `plain` sub-cases stay as they are.

## Files

- `tests/smoke.sh`: the sub-case loop in the heal descriptors section.

## Verification

Run the section against the code before the fix with the new assertion: the `order` sub-case must fail there and pass on the fixed code.

## Done when

- The `order` sub-case fails on the code before the fix and passes after it.
- The `quoted` and `plain` sub-cases and every other case are unchanged.

## Risks

- Emptying Done in one sub-case changes that board's report for the whole sub-case. The assertion should compare line positions, not counts.

## Source

A note from the review of [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68) and [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676).
