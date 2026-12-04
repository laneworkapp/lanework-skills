---
schema: 1
kind: card
title: "The merge-comment smoke cases pass on a prefix match and skip the real-then-merge order"
order: 15360
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:56:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:56:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The smoke cases for the merge-comment exception do not pin the exact match on the session, so a change to a prefix match would pass.

## What is wrong

The cases added to `sec_arm_pass` and `sec_lint_leases` cover a merge comment signed both ways and a merge comment followed by a real session's comment. A mutant that matches any session starting with `merge` in both scripts passes both sections (14 of 14 and 43 of 43). The order "real session first, merge comment after" is also not covered, though both scripts handle it correctly today.

## Proposal

- Add a card whose only agent comment carries `session: "merged"`: it must still print `unstaked` and `worked without a lease`.
- Add a card with a real-session comment followed by a merge comment: both scripts must name the real comment.

## Files

- `tests/smoke.sh`: the merge-comment blocks in `sec_arm_pass` and `sec_lint_leases`.

## Verification

Both sections pass on the current scripts and go red on a mutant that uses a prefix match in either script.

## Done when

- A prefix-match mutant fails both sections.
- The real-then-merge order has a case in both sections.

## Risks

- None beyond a few more fixture cards in two sections.

## Source

A note from the review of [arm-pass warns `unstaked` for a card that carries a merge comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e7a4f835-b5b0-4d53-8518-d0318ad1e43e).
