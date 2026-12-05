---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:51:53Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:51:53Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: split the validator probe's one failure line into three; the pass condition is unchanged.**

- **Files**: `tests/merge-case.sh` only, the probe's failure branch.
- **Lines**: the three of the body's table, by exit status and whether `ask-for-invalid` printed; the output still prints first.
- **No smoke case** (the body): the three stubs run by hand in a throwaway copy, before and after.
- **Order**: first of the three merge cards on branch `fix-merge`, its own commit.
