---
schema: 1
kind: card
title: "arm-pass warns `unstaked` for a card that carries a merge comment"
order: 18432
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}, {text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:55:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card stops the merge skill's own comment from counting as a session working a card, in `arm-pass.sh` and in `lint-leases.sh`, which apply the same rule.

## What is wrong

`arm-pass.sh` prints `unstaked` for a card in a working lane with no lease when any agent comment on it carries a session, unless the comment is signed `board`, `healer` or `shortcuts`. The merge comment is signed `{name: claude, kind: agent, model: <m>, session: "merge"}` (`merge`'s `signer()`), so every merged card sitting in Active is reported as worked without a lease. `lint-leases.sh` has the same test and prints `worked without a lease` for the same card.

Repro: a card in Active, no `claimed`, no `waiting`, whose only comment is a merge comment. `arm-pass.sh <board>` prints `arm` then `unstaked ... comments/<uuid>/index.md`. `lint-leases.sh <board>` prints `no lease: 1` and `worked without a lease <uuid>`.

## Proposal

- An agent comment whose `created.by.session` is exactly `merge` counts for nothing in both tests, beside the three app names. `merge` is the fixed session value of the merge comment (`skills/merge/references/rules.md` § The merge comment), and a real session id is a uuid, so it cannot collide.
- Matched on the session, not the name: the merge comment is signed `claude` when a model is given and `merge` when none is.
- The `arm` line still prints for the card, as it does for any unleased card in an agent lane.

## Files

- `skills/watch/scripts/arm-pass.sh`: the `row` awk clears `ses` when it is `merge`, and the header's `unstaked` paragraph names the exception.
- `skills/work/scripts/lint-leases.sh`: the stage-1 awk sets `wk` to 0 for that session, and the header's `worked without a lease` paragraph names it.
- `skills/watch/references/arming.md`: the `unstaked` row says a merge comment is no work.
- `tests/smoke.sh`: one case each in `sec_arm_pass` and `sec_lint_leases`.

## Verification

- `sec_arm_pass`: an Active card with no lease whose only agent comment is a merge comment (signed both ways, with and without a model) prints `arm` and no `unstaked`. The same card with a later agent comment carrying a real session still prints `unstaked` naming that comment.
- `sec_lint_leases`: the same two cards. The first gives no `worked without a lease` line, the second gives one.
- The repro rerun on a throwaway board from `mktemp -d`; `tests/smoke.sh` passes.

## Done when

- The repro prints no `unstaked` line from `arm-pass.sh` and no `worked without a lease` line from `lint-leases.sh`.
- A real session's comment on the same card still triggers both.

## Risks

- A person who hand-signs a comment with `session: "merge"` hides it from both checks. Only the merge script writes that value.

## Recommendation

Build: a one-condition change in two awk programs that already carry the same exclusion list.
