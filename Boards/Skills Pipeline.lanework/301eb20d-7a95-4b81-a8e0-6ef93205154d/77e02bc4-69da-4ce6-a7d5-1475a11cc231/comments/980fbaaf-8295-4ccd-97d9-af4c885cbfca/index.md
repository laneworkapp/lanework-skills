---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:09:41Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:09:41Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: § Open calls: drop the call; it is decided. The three families are in this build. Reason: same defect (a value YAML reads otherwise or refuses, written by the merge with no loss line), same functions, same refusal; left out, the adversarial reviewer meets the defect class inside the fix, and a follow-up reopens the same lines for a second full run. Write `None.`
- **Change**: § Proposal, **Opener**: add `@`, a backtick and `%` to the set. `lib.sh` already treats the three so (`HIDDEN_KEYS_PY`, test 4).
- **Change**: § Proposal, new bullet: a flow item, flow key or block key that is `?` alone or opens with `?` then a blank is refused.
- **Change**: § Proposal, new bullet: in a flow mapping, an unquoted key whose `:` is followed by a character other than a blank, `,`, `}` or the line end is refused (`{a:b}`). A quoted key (`{"a":b}`) and a colon inside a value (`{at: 2026-01-01T00:00:00Z}`) still read.
- **Change**: § Proposal, **Not**: remove the three families from the list.
- **Change**: § Verification: a raise case per family (`[@a]`, a backtick opener, `%a`, `[? a]`, `{? a: b}`, `{a:b}`); pins for `{"a":b}`, a stamp, and `[a:b]`.
- **Change**: § Risks, **Not closed**: the two families are closed here. Keep the sentence that the checks are a list of measured shapes.
- **Change**: § Risks, **Back to counsel if**: add: a new family turns up that is not a one-line refusal in the same checks.

The rest stands as written: the title, `rel` and `to` guard (the pass traceback included), the two template refusals, the order against 5f8521cb and 51892f02.
