---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:33:42Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:33:42Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: fix two of the three shapes in `by_kind`, leave the second `kind:` key as first-read and say so in the header**

- **Approach**: one key rule in `by_kind`, used both to find `kind` and to cut a bare value at the next key: a key is followed by a colon and then a blank or the end. Each shape below was run through this board's validator copy on a scratch board, which reads YAML as the app does.
  - `kind:human`, no blank: not the owner's, and `kind:agent` not an agent's. In a flow map it parses as a key named `kind:human` with no value, so `by` has no kind. In block form the file is refused (`expected a key: line`). Today both read `human`.
  - A quoted next key (`"q": y`, either quote) or a dotted one (`.x: y`) after a bare value in block form: the file parses and the kind is `human`, so the cut must take them. Today the value runs on.
  - `kind: human x:y`: parses as the one value `human x:y`, not the owner's. Today the cut takes `x:` as a key and reads `human`. Same rule, same fix.
  - Two `kind:` keys in one `by` map: the file is refused in flow and block form (`duplicate key kind`). No code change. The header of `BY_KIND_AWK` says the first is read and that such a file is the validator's finding.
  - `arm-pass.sh` header: the wording note on the sort, written from a run, not from the review note.
- **Not**: a duplicate-key detector. Counting `kind:` in the joined block cannot tell a key from the same text inside a quoted `name` or `session`, so it would turn a valid answer into a miss to cover a file the app does not load and the validator already fails. Not last-wins either: that is the top-level rule, and a nested duplicate has no reading at all. Not a rewrite of how callers join the block's lines: other reads in both callers depend on the join.
- **Split and order**: one worker. Lands before [lint-leases and arm-pass read session and name differently in a few hand-written shapes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9): that card's "no blank after the colon" item is this key rule in `row()`'s `by_val`, which names the `by_kind` key class, so it adopts the rule settled here instead of writing a second one. `row()` also reads `kind: agent` with a pattern of its own (`isag`); moving it onto `by_kind` belongs with that card, not this one. [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2) shares `lib.sh` and `sec_arm_pass` only: merge order, no shared function.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: new rows in the existing shape tables of `sec_lint_waiting` and `sec_arm_pass`, each under `LC_ALL=C` and `en_US.UTF-8`, red before and green after. The owner's: `kind: human` then `"q": y`, then `'q': y`, then `.x: y`. Not the owner's: flow `kind:human`, block `kind:human`, `kind: human x:y`. One row pins `kind:agent` as no ask in the lint. Every existing kind case passes unchanged, the `v2:` key and `human#me` rows above all. The header lines in both callers and the pages under `docs/scripts/` that describe the kind read are checked against the new rule. Full `tests/smoke.sh` green.
- **Open calls**: none
- **Back if**: the key rule changes the result of any existing smoke case; a shape above reads differently in the app than the validator copy showed; the fix needs a change to `by_val` or `isag` to pass; a quoted `kind` key (`"kind": human`, which the validator accepts) cannot be read by the same rule without a second pattern.
