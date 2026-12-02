---
schema: 1
kind: comment
created:  {at: 2026-12-02T00:37:24Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T00:37:24Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. Merged to `main` as `3ac20750` and `17a861a1`, pushed.

- **Built**: on a board whose guide draws answer buttons without a handle, the clear lint, the arm pass and the discovery settle step read a handle-free question with options as an ask, through one `shape_ask` in `lanework/scripts/lib.sh`.
- **Left out by the lead**: the last Files bullet (discovery and plan wording). The owner ruled that skills keep addressing every ask to a handle, so that wording stays.
- **Review**: round 1 rejected (a comment with no plain UTC stamp broke the lint and could refuse a valid settle), round 2 approved with four notes, none blocking.
- **Gate**: full smoke on merged `main`, six groups, 493 passed, 0 failed. `check-sizes` 59 rows, 0 wrong. `check-refs` 272 references, 0 missing.
- **Cost**, reviewer medians on a gated board of 1,000 comments: lint 8.24s to 14.02s, arm pass 15.46s to 21.44s. Below the gate, no measurable change and output byte for byte the same.
- **Follow-ups**: [The arm pass skips a comment file that starts with a byte-order mark](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2893395d-b7eb-4fba-8a8e-d6d519b5eeb3). The reading itself is due to change under [One strict format for a question with options, agreed with the app](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/435d64a9-aaf4-4470-8896-888c416ca3c5).

Changelog: Checks for asks missing their waiting mark now also catch a question posted without a leading handle on boards with the newer guide.
