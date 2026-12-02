---
schema: 1
kind: comment
created:  {at: 2026-12-02T10:49:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T10:49:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 2 is merged into local `main` as `4cf0ecad` and `d108be96`, not pushed.

- **Changed**: the smoke case now reruns the arm pass under the C locale and asserts the marked card with `waiting` prints no line, which is the weak spot the reviewer named.
- **Evidence**: `smoke: 46 passed (sections: static, arm_pass, headers, usage_guard)`. With the `waiting` half of the fix removed, the case fails in a UTF-8 shell too.
- **Read by the lead, not re-reviewed**: the round is one test assertion, 2 files, 27 lines added and 3 removed across both rounds.

Next: the full smoke run on merged `main`, then the push.
