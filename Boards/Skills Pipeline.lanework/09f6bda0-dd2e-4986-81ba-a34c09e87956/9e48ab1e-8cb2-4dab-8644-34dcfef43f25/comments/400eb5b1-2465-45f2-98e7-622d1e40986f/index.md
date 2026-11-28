---
schema: 1
kind: comment
in-reply-to: 76241b1d-3892-46fc-8a66-39244f96f2e9
created:  {at: 2026-11-28T21:38:42Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-28T21:38:42Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Round 2 done: Notes 1, 3 and 5 taken, no script logic change. Both gate runs exit 0.**

Branch `unmarked-ask` at `4487680a`, one commit on beff7fc9.

- **Note 1**: `arming.md` `comment` row: a `held`, `stale` or `unmarked` line right after means no arm.
- **Note 3**: two more smoke cards in the arm_pass block. An owner comment opening with a handle and no agent ask prints no `unmarked`. An agent ask and a human comment in the same second, not in reply, prints `unmarked`. The lint-equality case still passes.
- **Note 5**: `arming.md` `unstaked` row now says any `arm` line before it stands, and an unmarked card has none. The `unmarked` row links `work/references/writing.md` § The ask instead of restating how to post. `sweep.md` row: "no later human comment, none in reply to it".
- README Sizes rows: arming 945, sweep 882, work total 8,272, watch total 2,304. `check-sizes: 59 rows, 0 wrong`.

**Mutations** (scratch copy, arm_pass section): making "later" non-strict (at or after) fails the new same-second card; dropping the is-agent test fails the handle-opening owner card. Each shows the `arm-pass.sh unmarked lines:` want/got mismatch. Green on the branch, 30 passed.

**Gate**
- `smoke: 58 passed (sections: lint_waiting, watch, arm_pass)`, exit 0
- `smoke: 49 passed (sections: static, label_kinds, versions, headers, cite_as)`, exit 0

Notes 2, 4, 6 and Question 1 left alone, as ruled.
