---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:46:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:46:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: cases red first, then the fix in `below_gate()`, as the second and third commits on `build-migrate-pair`.**

- **Cases**: inside `sec_migrate`'s gate-faults block, one contiguous run before its `ok` line, which is reworded; the section keeps 14 `ok` lines. They collect every failure before exiting, so one red run shows each shape.
- **Broken copies**: the live `lib.sh` read at run time, with `unset -f <name>` appended for a lacking function (by name, whatever the function's layout) and an `echo` line prefixed for the noisy one. A guard checks that the named function exists in the live file and is gone in the copy.
- **Fix**: stdout discarded while sourcing; one `type` call each for `key_only_asks` and `guide_version`; a "below" verdict whose number is not below the gate is the `lib` fault; both docstrings follow.
