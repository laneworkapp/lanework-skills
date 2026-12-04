---
schema: 1
kind: card
title: "Dead none guards remain in two smoke loops"
order: 162816
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:02:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Remove the `[ "$g" = none ] ||` guard from the two `sec_lint_ask` loops whose lists no longer hold `none`, with the smoke check count unchanged.

## What is wrong

Both loops sit in `sec_lint_ask` in `tests/smoke.sh`, in the part that tests the guide-version gates:

- the loop `for g in 120 128; do OB="$T/Old$g.lanework"; ...; [ "$g" = none ] || mkguide "$OB" "$g"` (lint-ask below the gate);
- the loop `for g in 120; do FQB="$T/FQbelow$g Discovery.lanework"; ...; [ "$g" = none ] || mkguide "$FQB" "$g"` (file-question below the gate).

Checked on main: `$g` takes only 120 and 128 in the first and only 120 in the second, so `[ "$g" = none ]` is false on every pass and `mkguide` always runs. Neither loop body reads `none` anywhere else. The no-stamp case that replaced it is written out separately in the same section (the `NG` and `NGD` boards, which assert no guide file exists), so no coverage depends on the guard. The card's claim holds, and so does its list of two.

Other loops that name `none` in their lists keep a live guard and must stay as they are. Checked: the `RelGate` loop in `sec_plan` (`110 none 111`), the loops in `sec_lint_waiting` and `sec_arm_pass` (`none 128 129 130`), the two loops in `sec_post_comment` (`129 130 none` and `100 ... none`), and the `CiteC` loop in `sec_cite_as` (`114 116 none`). I found no third dead guard. Repro: `grep -n '= none \]' tests/smoke.sh` and compare each hit with the `for g in` line above it; only the two above lack `none` in the list.

## Proposal

In each of the two loops delete `[ "$g" = none ] || ` so the line reads `mkguide "$OB" "$g"` and `mkguide "$FQB" "$g"`. Change nothing else, including the loop lists and messages.

## Files

- `tests/smoke.sh`: the two lines above, in `sec_lint_ask`. No other file changes.

## Verification

- Before the edit: `grep -c '\[ "\$g" = none \] || mkguide "\$OB"\|\[ "\$g" = none \] || mkguide "\$FQB"' tests/smoke.sh` gives 2; after, it gives 0. Run `bash -n tests/smoke.sh` after the edit.
- The `sec_lint_ask` section passes with the same `ok` lines as before; the full run's count of `ok` lines is unchanged. The fixer runs the full smoke, as the repo requires for a smoke edit.
- No new smoke case: the change removes a branch that never ran.

## Done when

- Neither loop carries a `none` guard, and every other `none` guard is untouched.
- `bash -n tests/smoke.sh` is clean and a full `tests/smoke.sh` passes with the same count of `ok` lines.

## Risks

- Other open cards edit `tests/smoke.sh` and may conflict textually, but these are two single-line edits in `sec_lint_ask`. Rebase over them.
- A later change that adds `none` back to either list would need its guard back; the git history of this card says why it went.

## Recommendation

Build: a two-line cleanup of branches that cannot run, verified by the smoke pass.

## Source

A note from the review of [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63).
