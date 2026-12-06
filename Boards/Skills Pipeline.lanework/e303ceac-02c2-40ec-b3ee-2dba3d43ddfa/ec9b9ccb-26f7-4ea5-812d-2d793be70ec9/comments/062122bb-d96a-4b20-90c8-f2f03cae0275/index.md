---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:33:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T21:33:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: row 41 stands as work; the ruling in 6f849d0e that an anchor before `by` is not work is withdrawn**

Checked at `b5a76b1c`, the reader called directly on seven anchored and tagged stamps. No smoke section run.

- **Stands**: `by: &b {...}` with a session counts as work. That is the base verdict and the YAML verdict, and it follows from the rule in 22a48d8f with no rule of its own: the bare value holds a key end, the stamp is garbled, the text as written decides. The earlier "not work" was a limit accepted for want of a cheap fix, in the direction that hides work; the widened list removed it. "Every earlier row unchanged" in 22a48d8f is read as: no row changes except toward the base and YAML verdict, and each such row is named. Row 41 is named.
- **Same read, measured**: `by: !!map {...}` and a block `by: &b` with its entries on the lines below are garbled too and count with a session key. An anchored `by` with no session key does not count; one reading `human` stays the owner's.
- **One departure this opens**: `by: &b {..., session: "merge"}` counts as work, where YAML reads `merge`, the exception. Correct by the rule (a garbled stamp is never the exception) and it errs toward work.
- **Not**: reverting row 41. Not widening the read to `created: &a {...}`: row 42 stays the limit as ruled, since the walk never judges the value of `created` itself and no writer produces the shape.
- **Owed**, before review round 2, same fixer:
  - one row: an anchor before `by` with `session: "merge"`, W from both scripts, departure marked
  - the closing record's departures gain that row; its changed-reads line for the anchor before `by` already says work
  - the card body is not changed: neither anchor shape is in its table
- **Review**: adversarial round 2, unchanged; the reviewer is told row 41 is ruled.
- **Open calls**: none
- **Back if**: as in 22a48d8f.
