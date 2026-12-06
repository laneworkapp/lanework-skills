---
schema: 1
kind: card
title: "The heal order sub-case stops before its message when a lane line is missing"
order: 23552
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-04T17:17:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
A missing lane line in the heal order sub-case should fail with the assertion's message instead of stopping the run with none.

## What is wrong

In `tests/smoke.sh`, `sec_lane_actors`, the order sub-case assigns `LP=$(grep -n '^lane Proposed:' … | head -1 | cut …)` and `LD=` likewise for Done, under `set -euo pipefail`. With a line missing, `grep` exits 1 and the script stops at the assignment. Reproduced with those two lines on a one-line input: status 1, no output.

## Proposal

End each of the two assignments with `|| true`. The next line already tests both for empty and prints "order: want lane Proposed before lane Done" with the output.

## Files

| path | change |
|---|---|
| `tests/smoke.sh` | `\|\| true` on the `LP=` and `LD=` assignments in `sec_lane_actors` |

## Verification

- The two assignments and the assertion, run alone on input with no `lane Done:` line: before, no output; after, the message. Both exit 1.
- `tests/smoke.sh --only lane_actors` passes, as part of the branch's run.

## Done when

- A missing lane line prints the assertion's message and still fails.

## Risks

- None beyond the shared branch: it lands with [the review leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477), and so after [the restamp keys fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195).

## Open calls

None.

## Recommendation

Build: one line, tier haiku, on the branch of the review leftovers.

## Source

A note from the review of [The heal smoke order sub-case passes before the fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe5288de-e98a-48d5-a7ff-a7def60484cf).
