---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:03:24Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:03:24Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Checked both loops in `sec_lint_ask`: `$g` is 120 and 128 in the first and 120 in the second, so the `none` guard is false on every pass and the card's claim holds. The no-stamp case is written out separately in the same section, so no coverage rests on the guard.
Measured: listed every `= none` use in `tests/smoke.sh` and read each loop's list; the loops in `sec_plan`, `sec_lint_waiting`, `sec_arm_pass`, `sec_post_comment` and `sec_cite_as` still list `none`. No third dead guard.
Changed the body: loops named by section and fragment instead of line numbers, other loops listed as keep, verification given as a grep before and after. Recommendation: Build.
