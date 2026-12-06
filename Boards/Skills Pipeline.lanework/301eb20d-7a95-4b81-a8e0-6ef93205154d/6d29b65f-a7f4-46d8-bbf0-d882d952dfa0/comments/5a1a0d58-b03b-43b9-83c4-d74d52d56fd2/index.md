---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:37:53Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:37:53Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: Verification, the "Pin to settle at build" bullet, and the Risks bullet that points at it. The bullet's fact is wrong. Run on throwaway files, main `6966f0a5` beside a copy of `lib.sh` whose `KEY_END` takes the blank: a bare `name: a : b`, flow and block, is garbled today (it holds `: `, a key end) and stays garbled, with the same session, name and verdict in both. `name: a :` the same. `name: a :b` and `name: "a : b"` are clean in both. PyYAML refuses `{name: a : b}` and the block form, so there is no app verdict to match. Replace the bullet with a green-before-and-after case: bare `name: a : b`, flow and block, garbled, same values.
- **Change**: Proposal, first bullet. "does not grow in kind" goes back to "does not grow": the run above shows the same garbled set.
- **Change**: Verification and Risks, one pin in place of the one removed. What does move is `by_kind`'s cut of a bare kind inside a block that is already garbled: `kind: agent x : y` reads `agent x : y` today and `agent` after, `kind: agent : y` reads `agent : y` today and empty after. So `kind: human x : y` with a session turns from a session's work to not one. YAML refuses each of these maps. Accepted as the rule's own reading (a bare value is cut at a blank before the next key, and `x :` is now a key): the smoke pins the three, and the `by_kind` header says it.

The rest stands as written, the note on the one-reader card included.
