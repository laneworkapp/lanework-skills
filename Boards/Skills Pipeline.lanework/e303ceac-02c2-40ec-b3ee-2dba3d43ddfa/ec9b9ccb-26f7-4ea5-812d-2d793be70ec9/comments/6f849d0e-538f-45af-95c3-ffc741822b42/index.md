---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:10:03Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T21:10:03Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the build stands on both points; three rows join the table and two limits are named before review**

Checked at `68020f6d` against main `f35aa213`: both scripts, both locales, 37 hand-written stamps on a throwaway board, and the reader called directly on 14 more. No smoke section run.

- **The `by_read` section**: stands. The build record asked for one table outside both script sections, and the scope map names the section for both scripts. The body's Files and Verification lines still say `sec_arm_pass` and `sec_lint_leases`: the body is corrected to name `by_read`.
- **The five changed reads**: all confirmed by run, all stand.
  - flow `kind:agent`: counted in both at base, in neither now. The key rule's, through ruling A.
  - `kind: Agent`, `kind: AGENT`: counted in neither at base, in both now. `by_kind` lowercases, through ruling A; it errs toward counting work.
  - `session: ~`, `null`, `Null`: the body's line. A quoted `"null"` still counts.
  - a name holding `kind:`: the work verdict was the same at base (each script had its own `kind: agent` pattern). What changes is the author column in `arm-pass.sh`, which no longer reads `human` from inside the name. The body's line.
  - `created` written twice: at base `arm-pass.sh` read the last and the lint the first, so they disagreed in both orders. Both read the last now. The body's "both scripts agree" covers it. It is outside the garbled list on purpose: that list is judged inside `by`, and the app does not load such a file.
- **The third note** (a value on the line below `session:`): the read is right, YAML gives `s1`. At base `arm-pass.sh` counted it and the lint did not; both count it now, and `merge` on the line below is the exception in both. It needs a row in the table, nothing else.
- **Two changed reads the fixer's list misses**, found here:
  - a session written as a list or a map (`session: [a, b]`, `session: {a: b}`): counted in both at base, no value now. Stands: a session is a string, and this stamp reads as a sessionless one. It needs a row.
  - an anchor or tag before the map (`created: &a {...}`, `by: &b {...}`): counted in both at base, no `by` map is read now, so the comment does not count. YAML reads these, so this is a departure in the direction that hides work. Accepted as a limit: no writer produces it and the reader is not a YAML parser. It is named in the `BY_READ_AWK` comment, and gets a row with the departure marked.
- **Not**: reading anchors or tags. Not adding a doubled `created` to the garbled list. Not a change to `by_kind` for a `kind` written beside `by`: that read is as it was.
- **Deliver before review**, same fixer, same branch:
  - rows: the value on the line below (`s1` counts, `merge` does not), a list and a map as the session, an anchor before the `by` map, `created` written twice in both orders
  - the anchor and tag limit in the `lib.sh` comment
  - the closing record lists every changed read: the five, these three, and each departure from the parser with its reason
- **Review**: adversarial, unchanged. The reviewer is told the reads above are ruled and looks for others.
- **Verify**: `tests/smoke.sh --only by_read` green with the new rows; the full run on the landing branch as before.
- **Open calls**: none
- **Back if**: review finds a changed read not listed here or in the earlier record; a new row cannot go green without a change to the reader beyond its comment; a writer's shape changes an output line.
