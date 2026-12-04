---
schema: 1
kind: card
title: "The heal smoke order sub-case passes before the fix"
order: 174080
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T05:17:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:18:17Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The `order` sub-case in the heal descriptors smoke loop fails on the code before the fix, so it guards the order reading it was added for.

## What is wrong

In `tests/smoke.sh`, `sec_lane_actors`, the loop over `quoted`, `plain` and `order` (built by `mkcm`) empties the Proposed lane's body, gives its title or order line a trailing YAML comment, and asserts the dry run prints `lane Proposed: fill-body`. For the `order` sub-case that holds without the fix: an unreadable `order` only moves the lane to the end of the report, and it still gets `fill-body`.

Measured on a throwaway board founded from the pipeline templates, Proposed written `order: 3072 # x` with Proposed and Done both emptied, against the `heal-descriptors.py` from before commit 1782cbcf (its `order()` regex ended at `\s*$`, with no comment) and against main:

- before the fix: `lane Done: fill-body` is listed before `lane Proposed: fill-body`;
- on main: `lane Proposed: fill-body` before `lane Done: fill-body`.

The sub-case never looks at that order, so the `order()` half of the trailing-comment fix has no fail-before. (The `quoted` and `plain` sub-cases do: an unread title drops the lane from the set, so their `fill-body` line is missing before the fix. Not rerun here.)

## Proposal

In the `order` sub-case only: also empty the Done lane's body (`sed -i '' '$d'` on its `lane_file`, the same one-line body the Proposed lane has), and assert that the `lane Proposed:` line comes before the `lane Done:` line in the dry run, comparing line numbers (`grep -n`), not counts. The `quoted` and `plain` sub-cases keep their one assertion.

## Files

- `tests/smoke.sh`: the sub-case loop in `sec_lane_actors` (the "trailing YAML comment on a lane's title or order line" group).

## Verification

Smoke section `lane_actors` (`tests/smoke.sh --only lane_actors`):

- On main: passes.
- Fail-before: run the section with `HD` pointed at the script from `git archive 1782cbcf^ skills` (extracted to a mktemp dir), or with the `order()` regex in `heal-descriptors.py` temporarily set back to `order:\s*(-?[0-9.]+)\s*$`. The `order` sub-case must fail on the new ordering assertion, with the `fill-body` assertion still passing. Restore the file afterwards.

## Done when

- The `order` sub-case fails on the code before commit 1782cbcf and passes on main.
- The `quoted` and `plain` sub-cases and every other case are unchanged.

## Risks

- Emptying Done changes that board's report for the whole `order` sub-case (two `fill-body` lines, not one). The assertion compares line positions, so the count does not matter.
- The ordering check relies on the lane `order` values the template gives (Proposed 3072, Done 6144). A template change that reorders them would fail the case with its dry run printed, which is the right signal.

## Recommendation

Build: one extra emptied lane and one position assertion in a single sub-case give the `order()` fix its fail-before.

## Source

A note from the review of [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68) and [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676).
