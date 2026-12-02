---
schema: 1
kind: comment
created:  {at: 2026-12-02T10:36:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T10:36:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 1 is on branch `arm-pass-bom`, commit `b5ca9518`, not merged.

- **Changed**: `watch/scripts/arm-pass.sh` drops a leading byte-order mark before it parses a comment and before it checks a card for `waiting`. One new smoke case in section `arm_pass` covers a marked ask, the same ask unmarked, a marked card with `waiting`, and a marked owner comment.
- **Evidence**: `smoke: 46 passed (sections: static, arm_pass, headers, usage_guard)`. The new case failed against the script before the fix.
- **Found, not changed**: `fm_value` in `lanework/scripts/lib.sh` has the same gap, so a marked card or lane file still reads with no title and no order. That is outside this card and will be filed in Ideas.

Next: an independent review.
