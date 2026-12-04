---
schema: 1
kind: card
title: "The merge-comment smoke cases pass on a prefix match and skip the real-then-merge order"
order: 184320
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:56:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:53:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The merge-comment smoke cases go red on a prefix, substring or case-folded match of the session, and cover a real session's comment before a merge comment; the same build carries the `arm-pass.sh` parse fix of [ed717d37](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed717d37-4525-436b-ab5a-f8c6b7ab6f61).

## What is wrong

Both scripts read the exception as a session exactly equal to `merge`: `row()` in `skills/watch/scripts/arm-pass.sh` clears the session on `ses == "merge"`, and the stage-1 awk in `skills/work/scripts/lint-leases.sh` sets `wk` only when `s != "merge"`. The merge-comment blocks added to `sec_arm_pass` and `sec_lint_leases` use two sessions only, `merge` and `Lanework Pitwall`, so a looser match passes every case. The card's earlier counts (14 of 14 and 43 of 43) were not re-run here.

The order "real session first, merge comment after" is not covered either. Both scripts handle it by reading: `arm-pass.sh` keeps the latest comment that still has a session (`st_sess`, rows in time order), and a cleared merge session leaves the earlier real one; `lint-leases.sh` sets `wk` 0 for the merge comment and 1 for the real one, and names the latest with `wk`.

Repro, on a scratch copy of the repo (never the checkout): in the copy change `ses == "merge"` to `ses ~ /^merge/` in `arm-pass.sh` and `s != "merge"` to `s !~ /^merge/` in `lint-leases.sh`, then run `tests/smoke.sh --only arm_pass,lint_leases` there. Both sections stay green; they should not.

## Proposal

Add near-miss and order cases to the two existing merge-comment blocks, keeping their helpers (`acard`/`acom` in `sec_arm_pass`, `llcard`/`llby`/`llto` in `sec_lint_leases`):

- A card whose only agent comment carries `session: "merged"` (a prefix match clears it) and one carrying `session: "Merge"` (a case-fold clears it): each must still print `unstaked` naming that comment in `arm-pass.sh`, and `worked without a lease` in `lint-leases.sh`.
- A card with a real-session comment first and a merge comment after it (later `created.at`): both scripts must name the real-session comment, not the merge comment.
- Update the expected totals of the block (the `no lease: N` tally and the exact output line list in `lint-leases`; the `for u in` loops in `arm-pass`).

Folded in from [ed717d37](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed717d37-4525-436b-ab5a-f8c6b7ab6f61): the same two blocks also gain its block-form card, and `row()` gets its parse fix. Build the cases first, see the block-form one fail, then fix `row()`. Its body holds the repro and the analysis; this card keeps the Files and Done when for both.

## Files

- `tests/smoke.sh`: `sec_arm_pass`, the merge-comment block (new cards for `merged`, `Merge`, real-then-merge, and the block-form shapes of ed717d37; the `ok` line's wording); `sec_lint_leases`, the matching block with the same cards and the new expected output and tally.
- `skills/watch/scripts/arm-pass.sh`: `row()`, the session and name reads (the fix of ed717d37).

## Verification

Fail-before and pass-after, on a scratch copy of the repo:

- `tests/smoke.sh --only arm_pass,lint_leases` on main with the new cases: the block-form cases fail in `arm_pass` (the `row()` defect), everything else passes.
- With the prefix mutant above in the scratch copy: both sections go red on the `merged` card; with a case-fold mutant (`tolower(ses) == "merge"`) both go red on the `Merge` card.
- After the `row()` fix: `--only arm_pass,lint_leases` is green on the real scripts, and `tests/check-refs.sh` and `tests/check-sizes.sh` pass.

## Done when

- A prefix mutant and a case-fold mutant of the match each fail `arm_pass` and `lint_leases`.
- Both sections hold a real-then-merge case, and both name the real comment.
- The `row()` fix of ed717d37 is in, and its block-form cases pass in both sections.

## Risks

- A few more fixture cards in two sections; the `lint_leases` expected output is one exact string, so a case added in the wrong order breaks it. Place the new cards after the existing three.
- Sharing a build with ed717d37 means one commit touches a script and the tests; the test additions go first so the fix is shown to flip a red case.

## Recommendation

Build, with [ed717d37](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed717d37-4525-436b-ab5a-f8c6b7ab6f61) folded in: both edit the same two smoke blocks, and the script fix is shown by the cases this card adds.

## Source

A note from the review of [arm-pass warns `unstaked` for a card that carries a merge comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e7a4f835-b5b0-4d53-8518-d0318ad1e43e).
